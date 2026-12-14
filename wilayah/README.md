# Wilayah administratif Indonesia — edisi Kepmendagri 2025

## File utama: `wilayah_2025_lengkap.csv`

Satu baris per kode wilayah **Kepmendagri No 300.2.2-2138 Tahun 2025**, digabung dengan kode BPS dan koordinat dari data milik repo.

| Tingkat (`type`) | Baris | Ada kode BPS | Ada koordinat |
|---|---:|---:|---:|
| `PRO` provinsi | 38 | 38 | 38 |
| `KAB` kabupaten/kota | 514 | 514 | 514 |
| `KEC` kecamatan | 7.285 | 7.274 | 7.279 |
| `DES` desa/kelurahan | 83.762 | 83.619 | 0 |

| Kolom | Arti |
|---|---|
| `kd_dagri` | Kode Kemendagri tanpa titik (2/4/6/10 digit). **Teks** |
| `nama_dagri` | Nama menurut edisi 2025 |
| `type` | `PRO`, `KAB`, `KEC`, `DES` |
| `kd_induk_dagri` | Kode induk = prefix kode (KAB→2, KEC→4, DES→6 digit). Terverifikasi tanpa baris yatim |
| `kd_bps`, `nama_bps` | Kode wilayah kerja statistik BPS (2/4/7/10 digit) bila tersedia |
| `latitude`, `longitude` | WGS84, kosong bila tidak diketahui |
| `kelas_koordinat` | `pusat_pemerintahan` atau `perkiraan_toponim` |
| `sumber_koordinat` | `seed_sumbav2` atau keterangan Nominatim |
| `status_2025` | `tetap`, `ganti_ejaan`, `kode_baru_dari_seed` (90 desa pindah kode; BPS dibawa dari kode lama), `baru_2025` |
| `kd_dagri_seed`, `seed_id` | Kode/ID asal di data seed, untuk penelusuran |

Contoh memuat dengan kode tetap sebagai teks:

```python
import csv
with open("wilayah/wilayah_2025_lengkap.csv", encoding="utf-8") as f:
    rows = list(csv.DictReader(f))  # semua nilai string; kode tidak kehilangan nol awal
```

## File pendukung

| File | Isi |
|---|---|
| `wilayah_bps_saja.csv` | 14 kecamatan dan 584 desa yang hanya punya kode BPS (tidak ada di Kemendagri) |
| `wilayah_2025_ringkasan.json` | Jumlah per tingkat dan 14 kode lama tanpa padanan 2025 |
| `kemendagri_2025_delta.json` | Selisih seed vs 2025: 107 kode baru, 104 kode lama hilang (90 dengan kandidat kode baru), 778 beda ejaan |
| `koordinat_tambahan_2025.json` | 2 koordinat perkiraan untuk kecamatan baru (ODbL) |
| `sumber/kemendagri_2025/` | `wilayah.sql` asli (MIT), lihat README di dalamnya |
| `sumber/sumbav2_seed/` | Seed asli: `data.json` (92.194 baris, edisi pra-2025), SQLite koordinat, dan `SOURCE_README.md` yang menjelaskan metode koordinat |
| `scripts/merge_2025.py` | Pembangun ulang CSV lengkap |

Membangun ulang (Python 3.10+, tanpa dependency):

```bash
python -I wilayah/scripts/merge_2025.py wilayah/sumber/sumbav2_seed/data.json wilayah/sumber/kemendagri_2025/wilayah.sql wilayah wilayah/koordinat_tambahan_2025.json
```

Script berhenti bila jumlah referensi bukan 38/514/7.285/83.762. File SQL hanya dibaca sebagai teks.

## Makna koordinat

- Koordinat `pusat_pemerintahan` menunjuk ibu kota provinsi atau pusat kab/kota/kecamatan. Ini **bukan** centroid dan bukan alamat. Selisih ke titik tengah provinsi: median 67 km, maksimum 672 km.
- Verifikasi sumber: 97,4% titik jatuh di kabupaten yang benar (lihat `sumber/sumbav2_seed/SOURCE_README.md`).
- Gunakan untuk filter, agregasi, dan titik awal peta. **Jangan** dipakai sebagai titik asal/tujuan routing; pakai koordinat lokasi yang dikonfirmasi.

## Yang belum lengkap

| Kekurangan | Keterangan |
|---|---|
| Koordinat 6 kecamatan baru | Toili Jaya, Ukar Sengan, Mokwam, Masni Utara, Wasirawi, Moruj Mega tidak ditemukan di Nominatim |
| Kode BPS 8 kecamatan baru + 3 kecamatan lama | Sumber: Master File Desa BPS semester terbaru per provinsi |
| Koordinat desa/kelurahan | Belum ada sumber terbuka yang layak. Titik `place=village` dari OSM dapat dipakai dengan tinjauan manual karena 7.459 nama desa kembar |
| Edisi pengubah 300.2.2-2430/2025 | Belum dibandingkan per baris; menurut README sumber, perubahannya terutama pada data pulau |

## Pembaruan edisi

Saat Kepmendagri baru terbit: ambil SQL edisi baru ke `sumber/kemendagri_<tahun>/`, sesuaikan jumlah acuan di `merge_*.py`, lalu hasilkan file lengkap baru **tanpa menghapus** file edisi lama yang mungkin dipakai laporan historis.
