#!/usr/bin/env bash
# Unduh ekstrak OpenStreetMap dari Geofabrik dan verifikasi MD5-nya.
# Data berlisensi ODbL 1.0: tampilkan "© OpenStreetMap contributors" pada peta/rute publik.
set -euo pipefail

REGION="${REGION:-asia/indonesia}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="${DATA_DIR:-$HERE/../data}"
NAME="$(basename "${REGION:?}")-latest.osm.pbf"
URL="https://download.geofabrik.de/${REGION:?}-latest.osm.pbf"

mkdir -p -- "${DATA_DIR:?}"
cd -- "${DATA_DIR:?}"

echo "Mengunduh ${URL} ke ${DATA_DIR}"
# -C - melanjutkan unduhan yang terputus
curl -fL --retry 3 -C - -o "${NAME}" "${URL}"
curl -fsSL -o "${NAME}.md5" "${URL}.md5"

if command -v md5sum >/dev/null 2>&1; then
  md5sum -c "${NAME}.md5"
else
  expected="$(cut -d' ' -f1 "${NAME}.md5")"
  actual="$(md5 -q "${NAME}")"
  [ "${expected}" = "${actual}" ] || { echo "MD5 tidak cocok: ${actual} != ${expected}" >&2; exit 1; }
  echo "${NAME}: OK"
fi
