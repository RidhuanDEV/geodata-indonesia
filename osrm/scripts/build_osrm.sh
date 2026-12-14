#!/usr/bin/env bash
# Build data OSRM (algoritma MLD) dari file .osm.pbf memakai Docker.
# Butuh RAM bebas ±12-16 GB untuk Indonesia. Container dihapus otomatis (--rm).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$(cd "${DATA_DIR:-$HERE/../data}" && pwd)"
PBF="${PBF:-indonesia-latest.osm.pbf}"
PROFILE="${OSRM_PROFILE:-car}"
IMAGE="${OSRM_IMAGE:-osrm/osrm-backend:latest}"
BASE="${PBF%.osm.pbf}"

[ -f "${DATA_DIR:?}/${PBF:?}" ] || { echo "Tidak ada ${DATA_DIR}/${PBF}. Jalankan download_pbf.sh dulu." >&2; exit 1; }

run() { docker run --rm -t -v "${DATA_DIR:?}:/data" "${IMAGE:?}" "$@"; }

echo "[1/3] osrm-extract (profil ${PROFILE})"
run osrm-extract -p "/opt/${PROFILE}.lua" "/data/${PBF}"
echo "[2/3] osrm-partition"
run osrm-partition "/data/${BASE}.osrm"
echo "[3/3] osrm-customize"
run osrm-customize "/data/${BASE}.osrm"

echo "Selesai. Jalankan: OSRM_FILE=${BASE}.osrm docker compose -f osrm/docker-compose.yml up -d"
