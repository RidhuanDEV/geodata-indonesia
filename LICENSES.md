# Lisensi dan atribusi

Repo ini memakai lisensi berbeda per bagian. Lisensi pihak ketiga tidak dapat diganti oleh repo ini.

| Bagian | Sumber | Lisensi | Kewajiban pengguna |
|---|---|---|---|
| Script: `wilayah/scripts/*`, `osrm/*` | Pemilik repo | **MIT** ([LICENSE](LICENSE)) | Sertakan pemberitahuan hak cipta dan lisensi MIT |
| Data milik pemilik repo: `wilayah/sumber/sumbav2_seed/*`, kolom `kd_bps`, `nama_bps`, koordinat kelas `pusat_pemerintahan`, serta struktur dan kompilasi `wilayah/*.csv` / `*.json` | Pemilik repo (seed proyek SUMBAv2) | **CC BY 4.0** — https://creativecommons.org/licenses/by/4.0/ | Atribusi: "Data wilayah © 2026 RidhuanDEV, CC BY 4.0", beserta tautan ke repo ini dan keterangan bila data diubah |
| `wilayah/sumber/kemendagri_2025/wilayah.sql` serta kolom `kd_dagri` / `nama_dagri` | [cahyadsn/wilayah](https://github.com/cahyadsn/wilayah), kompilasi Kepmendagri No 300.2.2-2138 Tahun 2025 | **MIT**, © 2025 cahya dsn | Pertahankan pemberitahuan hak cipta dan teks lisensi (ada di header `wilayah.sql`) |
| Koordinat kelas `perkiraan_toponim` (`wilayah/koordinat_tambahan_2025.json`) | Nominatim / OpenStreetMap | **ODbL 1.0** — https://opendatacommons.org/licenses/odbl/1-0/ | Atribusi "© OpenStreetMap contributors". Database turunan yang dipublikasikan wajib tetap ODbL (share-alike) |
| Data jalan dari `osrm/scripts/download_pbf.*` (tidak ada di git) | Ekstrak OpenStreetMap dari [Geofabrik](https://download.geofabrik.de/asia/indonesia.html) | **ODbL 1.0** | Atribusi "© OpenStreetMap contributors" pada peta/rute publik, dengan menyebut ODbL. Share-alike berlaku bila database OSM yang **dimodifikasi** dipublikasikan |

Catatan: koordinat `pusat_pemerintahan` pada seed pernah **diverifikasi** dengan Nominatim. Verifikasi tidak menyalin data OSM, tetapi mencantumkan atribusi OSM saat koordinat tampil di peta publik tetap dianjurkan.

Kode wilayah bersumber dari Keputusan Menteri Dalam Negeri. Verifikasi terhadap salinan resmi dianjurkan sebelum dipakai untuk keperluan legal atau administratif.

Referensi: [OpenStreetMap Copyright](https://www.openstreetmap.org/copyright), [OSMF Licence and Legal FAQ](https://osmfoundation.org/wiki/Licence_and_Legal_FAQ).
