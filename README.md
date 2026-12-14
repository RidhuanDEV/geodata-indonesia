# geodata-indonesia

Data referensi peta dan wilayah administratif Indonesia yang dapat dipakai ulang lintas proyek.

| Folder | Isi | Ukuran di git |
|---|---|---|
| [wilayah/](wilayah/README.md) | Kode wilayah **Kepmendagri 2025** lengkap (38 provinsi, 514 kab/kota, 7.285 kecamatan, 83.762 desa/kelurahan) + kode BPS + koordinat pusat pemerintahan, beserta sumber mentahnya | ±40 MB |
| [osrm/](osrm/README.md) | Resep routing jalan: unduh OSM Indonesia dari Geofabrik, build OSRM (MLD), jalankan server | Script saja; data peta **tidak** di-commit |

## Pakai cepat

```bash
git clone <url-repo> geodata-indonesia
```

- **Data wilayah:** baca langsung `wilayah/wilayah_2025_lengkap.csv` (UTF-8, header di baris pertama, kode sebagai teks).
- **Routing:** `osrm/scripts/download_pbf.sh` → `osrm/scripts/build_osrm.sh` → `docker compose -f osrm/docker-compose.yml up -d`. Versi PowerShell tersedia (`.ps1`).

## Aturan pakai yang perlu diingat

1. **Kode wilayah adalah teks.** Jangan simpan sebagai angka, karena nol awal dan panjang kode menentukan tingkat (Dagri 2/4/6/10 digit, BPS 2/4/7/10 digit).
2. **Nama bukan kunci.** Ada ratusan nama kecamatan dan ribuan nama desa yang kembar. Cocokkan lewat kode.
3. **Koordinat wilayah adalah pusat pemerintahan**, bukan centroid atau alamat. Cocok untuk filter dan titik awal peta, tidak untuk menghitung rute atau ETA ke lokasi sebenarnya.
4. **Edisi penting.** Data mengikuti Kepmendagri 300.2.2-2138/2025. Saat edisi baru terbit, tambahkan sebagai edisi baru; jangan menimpa data yang dipakai laporan lama.

## Lisensi

Per bagian, lihat [LICENSES.md](LICENSES.md):
- Script: **MIT** ([LICENSE](LICENSE)).
- Data milik repo: **CC BY 4.0**.
- Kode Kemendagri dari cahyadsn/wilayah: **MIT** (© 2025 cahya dsn).
- Data OSM/Geofabrik dan titik Nominatim: **ODbL**, wajib atribusi "© OpenStreetMap contributors".
