# OSRM Indonesia — resep routing jalan

File data peta (`.osm.pbf` ±1,6 GB, hasil OSRM ±8 GB) **tidak disimpan di git**. GitHub menolak file di atas 100 MB, dan data OSM Geofabrik diperbarui setiap hari. Repo ini menyimpan cara membuatnya ulang secara konsisten.

## Langkah

| Langkah | Linux/macOS | Windows PowerShell | Hasil di `osrm/data/` |
|---|---|---|---|
| 1. Unduh OSM Indonesia + cek MD5 | `osrm/scripts/download_pbf.sh` | `osrm\scripts\download_pbf.ps1` | `indonesia-latest.osm.pbf` |
| 2. Build OSRM (extract → partition → customize, algoritma MLD) | `osrm/scripts/build_osrm.sh` | `osrm\scripts\build_osrm.ps1` | `indonesia-latest.osrm*` |
| 3. Jalankan server | `docker compose -f osrm/docker-compose.yml up -d` | sama | API di `http://localhost:5000` |

Uji cepat (Monas → Bundaran HI, urutan koordinat **lng,lat**):

```text
curl "http://localhost:5000/route/v1/driving/106.8272,-6.1754;106.8229,-6.1950?overview=false"
```

## Kebutuhan

- Docker. Image default `osrm/osrm-backend:latest`; **pin tag** lewat `OSRM_IMAGE` untuk build yang dapat diulang, karena data hasil build harus dijalankan dengan versi OSRM yang sama.
- RAM bebas ±12–16 GB saat extract Indonesia; disk kosong ≥20 GB. Linux lebih stabil daripada Docker Desktop di Windows.
- Waktu: extract 15–45 menit, partition 5–15 menit, customize 2–5 menit (perkiraan, tergantung mesin).

## Variabel

| Variabel | Default | Dipakai oleh |
|---|---|---|
| `REGION` | `asia/indonesia` | download (path Geofabrik, mis. `asia/indonesia/java` untuk Jawa saja) |
| `DATA_DIR` | `osrm/data` | download, build |
| `PBF` | `indonesia-latest.osm.pbf` | build |
| `OSRM_PROFILE` | `car` | build (`car`, `bicycle`, `foot`) |
| `OSRM_IMAGE` | `osrm/osrm-backend:latest` | build, compose |
| `OSRM_DATA_DIR` | `./data` (relatif ke compose) | compose |
| `OSRM_FILE` | `indonesia-latest.osrm` | compose |
| `OSRM_PORT` | `5000` | compose |

Bila sudah punya hasil build OSRM MLD di folder lain, cukup arahkan `OSRM_DATA_DIR` dan `OSRM_FILE` ke sana tanpa build ulang.

## Catatan pemakaian

- Server demo publik `router.project-osrm.org` tidak untuk produksi; pakai instance sendiri.
- Kirim koordinat lokasi yang **dikonfirmasi**. Koordinat pusat pemerintahan di `wilayah/` tidak cocok sebagai titik asal/tujuan.
- Aplikasi sebaiknya memberi timeout dan jalur cadangan (urutan manual) saat OSRM tidak tersedia; jangan menampilkan ETA nol.
- Tampilkan atribusi "© OpenStreetMap contributors" (ODbL) pada peta/rute publik. Lihat [LICENSES.md](../LICENSES.md).

Sumber: [Geofabrik Indonesia](https://download.geofabrik.de/asia/indonesia.html), [OSRM backend](https://github.com/Project-OSRM/osrm-backend).
