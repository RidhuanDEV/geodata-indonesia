#!/usr/bin/env node
/**
 * Merges the coordinates held in `lokasi_pro_kab_kec.db` into `data.json`.
 *
 * `data.json` is the file the seeder actually reads. The SQLite database is the
 * upstream source for the `latitude` / `longitude` fields only - every other
 * field in `data.json` is authoritative and is never touched by this script.
 *
 * Usage:
 *   node apply-coordinates.js            apply coordinates and rewrite data.json
 *   node apply-coordinates.js --check    verify data.json matches the database
 *   node apply-coordinates.js --dry-run  report what would change, write nothing
 *
 * Requires Node 22 or newer
 */

const fs = require('fs');
const path = require('path');

const HERE = __dirname;
const DB_PATH = path.join(HERE, 'lokasi_pro_kab_kec.db');
const JSON_PATH = path.join(HERE, 'data.json');

/** Bounding box of Indonesia, used as a coarse sanity check on every value. */
const BOUNDS = { minLat: -11.5, maxLat: 6.5, minLng: 94.5, maxLng: 141.5 };

const args = new Set(process.argv.slice(2));
const CHECK_ONLY = args.has('--check');
const DRY_RUN = args.has('--dry-run');

function fail(message) {
  console.error(`✗ ${message}`);
  process.exit(1);
}

function readCoordinates() {
  let DatabaseSync;
  try {
    ({ DatabaseSync } = require('node:sqlite'));
  } catch {
    fail('node:sqlite is unavailable. Node 22 or newer is required.');
  }

  const db = new DatabaseSync(DB_PATH, { readOnly: true });
  const rows = db
    .prepare(
      'SELECT id, lat, lng FROM lokasi_administratif_pro_kab_kec ORDER BY id',
    )
    .all();
  db.close();

  const coordinates = new Map();
  for (const row of rows) {
    if (row.lat === null || row.lng === null) {
      fail(`row id=${row.id} has no coordinate in the database`);
    }

    const insideBounds =
      row.lat >= BOUNDS.minLat &&
      row.lat <= BOUNDS.maxLat &&
      row.lng >= BOUNDS.minLng &&
      row.lng <= BOUNDS.maxLng;

    if (!insideBounds) {
      fail(`row id=${row.id} is outside Indonesia: (${row.lat}, ${row.lng})`);
    }

    coordinates.set(row.id, { latitude: row.lat, longitude: row.lng });
  }

  return coordinates;
}

/**
 * Rebuilds every record with `latitude` / `longitude` placed directly after
 * `type`, so the coordinate pair sits with the other data fields rather than
 * being appended after the audit columns.
 */
function withCoordinates(records, coordinates) {
  let applied = 0;

  const result = records.map((record) => {
    const coordinate = coordinates.get(record.id);
    const rebuilt = {};

    for (const key of Object.keys(record)) {
      if (key === 'latitude' || key === 'longitude') {
        continue; // dropped here, re-inserted from the database below
      }

      rebuilt[key] = record[key];

      if (key === 'type' && coordinate) {
        rebuilt.latitude = coordinate.latitude;
        rebuilt.longitude = coordinate.longitude;
        applied++;
      }
    }

    // Safety net for any record that somehow lacks a `type` field.
    if (coordinate && !('latitude' in rebuilt)) {
      rebuilt.latitude = coordinate.latitude;
      rebuilt.longitude = coordinate.longitude;
      applied++;
    }

    return rebuilt;
  });

  return { result, applied };
}

/** Confirms the rewrite only ever adds coordinates, never alters other data. */
function assertOnlyCoordinatesChanged(before, after) {
  if (before.length !== after.length) {
    fail(`record count changed: ${before.length} -> ${after.length}`);
  }

  for (let i = 0; i < before.length; i++) {
    const original = before[i];
    const rebuilt = after[i];

    for (const key of Object.keys(original)) {
      if (key === 'latitude' || key === 'longitude') {
        continue;
      }

      if (JSON.stringify(original[key]) !== JSON.stringify(rebuilt[key])) {
        fail(`field "${key}" changed on record id=${original.id}`);
      }
    }
  }
}

function summarise(records) {
  const counts = {};

  for (const record of records) {
    const type = record.type ?? '(none)';
    counts[type] ??= { total: 0, withCoordinates: 0 };
    counts[type].total++;

    if (record.latitude !== undefined && record.longitude !== undefined) {
      counts[type].withCoordinates++;
    }
  }

  return counts;
}

function main() {
  const rawJson = fs.readFileSync(JSON_PATH, 'utf8');
  const records = JSON.parse(rawJson);

  if (!Array.isArray(records)) {
    fail('data.json is not a JSON array');
  }

  // Re-serialising an untouched parse must reproduce the file byte for byte,
  // otherwise rewriting it would silently reformat unrelated records.
  if (JSON.stringify(records, null, 2) !== rawJson) {
    fail(
      'data.json is not in the expected format (2-space indented JSON array). ' +
        'Refusing to rewrite it, as doing so would produce an unrelated diff.',
    );
  }

  const coordinates = readCoordinates();
  const { result, applied } = withCoordinates(records, coordinates);
  assertOnlyCoordinatesChanged(records, result);

  if (applied !== coordinates.size) {
    fail(`applied ${applied} coordinates but the database holds ${coordinates.size}`);
  }

  const output = JSON.stringify(result, null, 2);
  const identical = output === rawJson;

  console.log(`records in data.json : ${records.length}`);
  console.log(`coordinates in db    : ${coordinates.size}`);
  console.log(`coordinates applied  : ${applied}`);

  for (const [type, count] of Object.entries(summarise(result)).sort()) {
    console.log(
      `  ${type.padEnd(6)} ${String(count.total).padStart(6)} rows, ${count.withCoordinates} with coordinates`,
    );
  }

  if (CHECK_ONLY) {
    if (identical) {
      console.log('\n✓ data.json is up to date with the database');
      return;
    }

    fail('data.json does not match the database. Run without --check to update.');
  }

  if (identical) {
    console.log('\n✓ data.json already up to date, nothing written');
    return;
  }

  if (DRY_RUN) {
    console.log('\n--dry-run: data.json would be updated, nothing written');
    return;
  }

  fs.writeFileSync(JSON_PATH, output);
  console.log('\n✓ data.json updated');
}

main();
