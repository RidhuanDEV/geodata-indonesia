# E-Manifest Backend Monorepo - Lookup Lokasi Administratif Seeding Data

Folder ini berisi data seeding untuk tabel `r_lokasi_administratif` beserta sumber data koordinatnya.

## Daftar File

| File                     | Keterangan                                                                                 |
| ------------------------ | ------------------------------------------------------------------------------------------ |
| `data.json`              | File yang dibaca langsung oleh seeder. **Ini satu-satunya file yang dipakai saat runtime.** |
| `lokasi_pro_kab_kec.db`  | Database SQLite, sumber hulu untuk kolom `latitude` / `longitude`                            |
| `schema_pro_kab_kec.sql` | Skema dari database SQLite di atas                                                           |
| `apply-coordinates.js`   | Script untuk menyalin koordinat dari database SQLite ke `data.json`                          |

## Koordinat

Kolom `latitude` dan `longitude` bersifat **nullable** karena level `DES` tidak memiliki sumber koordinat sama sekali.

### Koordinat merupakan titik pusat administratif, bukan centroid geometris

Nilai koordinat menunjuk ke **pusat pemerintahan** suatu daerah, bukan titik tengah wilayahnya:

- Untuk `PRO`, koordinat menunjuk ke ibu kota provinsi (Aceh → Banda Aceh, Sulawesi Tenggara → Kendari).
- Untuk `KAB`, koordinat menunjuk ke pusat kota/kabupaten yang bersangkutan.

Jarak antara koordinat provinsi dan titik tengah geografisnya berkisar pada median 67 km dan maksimum 672 km (Sulawesi Tenggara, karena Kendari berada di daratan utama sementara wilayah provinsinya membentang sampai Wakatobi).

Data ini cocok dipakai sebagai titik pin default atau titik awal peta ketika pengguna memilih suatu daerah

### Verifikasi

Koordinat telah diverifikasi terhadap instance Nominatim: dari 1.052 baris yang diuji, 97,4% jatuh di dalam kabupaten yang benar dan 97,8% di dalam provinsi yang benar. Sebagai pembanding, pengujian yang sama dengan koordinat yang diacak hanya menghasilkan 0,5% dan 10,5%. Selisih terhadap hasil forward geocoding memiliki median 2,46 km

### Mengenai 34 baris isian manual

Koordinat untuk 34 kecamatan berikut diisi secara manual, karena tidak dapat di-geocode secara otomatis. Nilainya sudah tergabung di `lokasi_pro_kab_kec.db`

```
847, 848, 1103, 1117, 1119, 1231, 1236, 1296, 4445, 4789, 4913, 5847,
6098, 6225, 6352, 6353, 6354, 6362, 6403, 6407, 6488, 7319, 7320, 7323,
7325, 7329, 7330, 7331, 7334, 7335, 7357, 7369, 7460, 7554
```

Baris-baris ini ditulis dengan 5 angka desimal (setara presisi ~1,1 meter), jauh lebih halus daripada akurasi data ini yang berada pada orde kilometer — jadi **jumlah angka desimal yang lebih sedikit bukan berarti akurasinya lebih rendah**. Pada pengujian, ke-34 baris ini justru sedikit lebih akurat daripada data massal (median selisih 2,23 km berbanding 2,46 km, maksimum 13,6 km berbanding 142,6 km).

Nilai-nilai tersebut juga tidak dapat digantikan oleh hasil geocoding Nominatim. Dari 34 baris, hanya 6 yang mendapatkan hasil yang benar-benar cocok (nama dan kabupaten sesuai); 21 baris tidak menghasilkan apa pun, dan sisanya hanya cocok dengan objek lain seperti sekolah, jalan, atau pulau. Wilayah yang tidak terliput sebagian besar berada di Papua (Sarmi, Mamberamo Raya, Waropen, Asmat, Puncak) dan Nias. Ketidaktersediaan data OSM inilah yang menjadi alasan pengisian manual dilakukan sejak awal.

Untuk 6 baris yang cocok pun, nilai manual yang ada sudah berdekatan dengan hasil Nominatim (4 di antaranya berselisih di bawah 1,6 km), sehingga penggantian tidak memberi perbaikan yang berarti. Bila suatu saat baris-baris ini perlu ditinjau ulang, mulai dari daftar id di atas.

## Memperbarui Koordinat

Bila `lokasi_pro_kab_kec.db` diperbarui, jalankan script berikut untuk menyalin nilainya ke `data.json`:

```bash
cd prisma/seeding/data/lookup_lokasi_administratif

node apply-coordinates.js            # terapkan koordinat, tulis ulang data.json
node apply-coordinates.js --check    # periksa apakah data.json sudah sesuai database
node apply-coordinates.js --dry-run  # laporkan perubahan tanpa menulis file
```

Script membutuhkan NodeJS 22 atau lebih baru (memakai modul bawaan `node:sqlite`, tanpa dependency tambahan).

Script hanya menyentuh field `latitude` dan `longitude`. Sebelum menulis, script memastikan `data.json` dapat di-parse dan di-serialisasi ulang secara identik byte per byte, lalu memverifikasi bahwa tidak ada field lain yang berubah. Bila salah satu pemeriksaan gagal, script berhenti tanpa menulis apa pun.

## Catatan untuk Perubahan Data

Seeder (`prisma/seeding/seeder/lookup_lokasi_administratif.ts`) melakukan sinkronisasi setiap kali dijalankan, bukan sekadar mengisi tabel kosong. Pencocokan baris memakai primary key, karena `id` di-assign secara eksplisit dari `data.json` sehingga konsisten di seluruh environment.

Perilakunya:

| Kondisi baris                          | Tindakan                                        |
| -------------------------------------- | ----------------------------------------------- |
| Ada di `data.json`, belum ada di DB     | Di-insert                                       |
| Ada di keduanya, ada field yang berbeda | Di-update pada field yang berbeda saja          |
| Ada di keduanya, isinya sama            | Tidak disentuh (tidak ada query tulis sama sekali) |
| Ada di DB, tidak ada di `data.json`     | **Dibiarkan**, hanya dilaporkan sebagai peringatan |

Field yang disinkronkan: `kd_dagri`, `nama_dagri`, `kd_bps`, `nama_bps`, `type`, `latitude`, `longitude`, dan `status`. Kolom `created_date` dan `created_by` sengaja tidak ikut disinkronkan agar metadata insert awal suatu baris tidak pernah tertimpa.

> Karena `status` ikut disinkronkan, baris yang statusnya diubah manual di database akan dikembalikan mengikuti nilai di `data.json` pada saat seeder dijalankan lagi.

Baris tidak pernah dihapus oleh seeder. Tabel `alamat_entitas`, `akun`, dan `manifest` memiliki foreign key ke tabel ini, sehingga penghapusan baris akan ditolak (`alamat_entitas`, `ON DELETE RESTRICT`) atau justru meng-`NULL`-kan referensi pada baris yang sudah ada (`akun` dan `manifest`, `ON DELETE SET NULL`).

Karena sinkronisasi sudah ditangani seeder, perubahan pada `data.json` cukup disebarkan dengan menjalankan `prisma db seed` — tidak perlu membuat migration backfill. Migration hanya diperlukan bila ada perubahan struktur kolom.
