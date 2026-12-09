# Software Requirements Specification (Ringkas) — Klinik UAD

**Versi:** 1.0  
**Tanggal:** 2026-12-09  
**Kelompok:** Klinik UAD (Naufal Adna Garibaldi, Sagara Imam Samudra, MHD Rafy Firdaus, Mohamad Arief Gunadi)

---

## 1. Tujuan Dokumen

Dokumen ini mendefinisikan kebutuhan fungsional dan non-fungsional aplikasi **Klinik UAD** (layanan pendaftaran poli, pemantauan antrean, rekam medis terproteksi, pengingat obat, konsultasi awal, dan kartu pasien digital untuk sivitas akademika UAD) sebagai dasar perancangan UI (M03) dan implementasi Flutter (M04–M05).

---

## 2. Kebutuhan Fungsional

| ID | Deskripsi | Sumber User Story | Prioritas |
|---|---|---|---|
| FR-01 | Sistem menerima input booking (poli, dokter, tanggal/jadwal), memvalidasi form, menyimpan janji temu, serta menampilkan nomor dan status antrean | US-01 | Must |
| FR-02 | Sistem memverifikasi PIN 4 digit dan hak akses peran sebelum menampilkan riwayat kunjungan, diagnosis, gejala, tanda vital, alergi, dan resep milik pasien | US-02 | Must |
| FR-03 | Sistem menyediakan pengelolaan pengingat lokal minum obat dan jadwal kontrol dengan kondisi default nonaktif, serta membatalkan notifikasi saat dimatikan | US-03 | Must |
| FR-04 | Sistem menerima dan menyimpan pengajuan sesi konseling atau konsultasi awal dengan pembatasan akses hanya bagi pasien pemilik dan dokter/konselor terkait | US-04 | Must |
| FR-05 | Sistem menampilkan dan memungkinkan pembaruan profil kesehatan pasien serta menampilkan kartu pasien digital untuk keperluan check-in | US-05 | Must |
| FR-06 | Sistem menegakkan autentikasi berbasis peran, menampilkan kebijakan privasi sebelum pengumpulan data, dan mencatat persetujuan pengguna | US-06 | Must |
| FR-07 | Sistem menghapus seluruh data uji lokal (janji temu, rekam medis lokal, pengingat, token, dan hash/salt PIN) dalam ≤ 2 ketukan setelah pengguna mengonfirmasi | US-PRV-03 | Must |
| FR-08 | Sistem mengekspor salinan riwayat kesehatan dan data milik pasien dalam format portabel (JSON/CSV) tanpa menyertakan data pasien lain, token sesi, atau hash PIN | US-PRV-04 | Should |

---

## 3. Kebutuhan Non-Fungsional

Disalin dari `docs/01-compliance/requirements-catalog.md` (M01) dengan status verifikasi sesuai `docs/01-compliance/evidence/README.md`:

| ID | Kategori | Deskripsi | Cara Verifikasi | Status |
|---|---|---|---|---|
| PRV-01 | Privasi | Memakai data sintetis dan membatasi jenis data sesuai fitur; tidak mengumpulkan GPS, ID pelacakan, kontak, biometrik mentah, kamera, NIK, atau pembayaran pada M01–M04 | Cek manifest izin APK & tinjauan kode/R1 | ✅ M01 (baseline) |
| PRV-02 | Privasi | Tidak memakai SDK analitik/iklan pihak ketiga dan meninjau dependensi sebelum rilis | Tinjau `pubspec.yaml` dan `pubspec.lock` | ✅ M01 (baseline) |
| PRV-03 | Privasi | Pengguna dapat menghapus data uji lokal dalam ≤ 2 ketukan dari Privasi & Data beserta konfirmasi, tanpa CS | Uji manual: Profil → Privasi & Data → Hapus → Konfirmasi | Belum (M04) |
| PRV-04 | Privasi | Pasien dapat melihat dan mengekspor salinan data miliknya dalam format portabel tanpa data pasien lain, token sesi, atau hash PIN | Uji ekspor: periksa isi file JSON/CSV | Belum (M04) |
| PRV-05 | Privasi | Pengguna dapat membuka kebijakan privasi dari aplikasi sebelum memberi data (identitas pengelola, tujuan, data, retensi, hak, kontak `2300016055@webmail.uad.ac.id`) | Uji alur onboarding/login → buka Kebijakan Privasi | Belum (M03–M04) |
| PRV-06 | Privasi | Pasien dapat memperbarui profil miliknya dan mengajukan koreksi diagnosis/resep kepada petugas berwenang dengan pencatatan perubahan klinis | Uji simulasi pembaruan profil & ajuan koreksi | Belum (M04–M05) |
| UX-01 | UX | Audit R5 dijalankan pada setiap rilis milestone, mencatat hasil/perbaikan, dan ditinjau anggota lain sebelum lulus | Tinjau dokumen audit R5 & bukti review | Belum (berkelanjutan) |
| UX-02 | UX | Fitur opsional (pengingat) default MATI; pengguna dapat menarik persetujuan/mematikan pengingat tanpa tekanan dan tanpa menghapus rekam medis | Uji manual: cek toggle default & efek saat dimatikan | Belum (M04) |
| UX-03 | UX | Teks ≥ 14sp, kontras warna AA, dan label aksesibilitas pada kontrol utama | Audit desain Figma (M03) & uji pembesaran teks/screen reader (M04) | Belum (M03–M04) |
| UX-04 | UX | Menandai prototipe, data sintetis, dan simulasi; klaim fitur sesuai implementasi dan bukti | Inspeksi teks UI & dokumen kepatuhan | ✅ M01 (baseline) |
| SEC-01 | Keamanan | Token, hash PIN, salt, dan kunci disimpan di `flutter_secure_storage`, bukan `SharedPreferences` | Code review `SecureStorageService` & uji storage native | ✅ M01 (baseline kode) |
| SEC-02 | Keamanan | PIN memakai PBKDF2-HMAC-SHA256 (120.000 iterasi), salt acak 16 byte, dan batas percobaan (5 kali, kunci 30 detik) | Unit test `pin_service_test.dart` & uji manual lockout | ✅ M01 (baseline kode) |
| SEC-03 | Keamanan | `allowBackup=false`, lint `avoid_print` aktif, tidak mencetak data sensitif di build release | Cek `apk-manifest.txt`, `flutter-analyze.txt`, `source-review.txt` | ✅ M01 |
| SEC-04 | Keamanan | `.env`, token, dan berkas signing dikecualikan dari repo serta diperiksa di working tree/riwayat Git | Cek `.gitignore` dan `source-review.txt` | ✅ M01 (baseline) |
| SEC-05 | Keamanan | HTTP/cleartext dilarang melalui `network_security_config`; integrasi backend wajib HTTPS | Cek `apk-network-config.txt` & `apk-manifest.txt` | ✅ M01 (konfigurasi) |
| SEC-06 | Keamanan | Izin dibatasi sesuai fitur; APK release M01–M04 tanpa izin `INTERNET`, kamera, lokasi, atau kontak | Cek `apk-permissions.txt` | ✅ M01 |
| SEC-07 | Keamanan | Akses dibatasi berdasarkan peran, pemilik data, dan hubungan pelayanan; pasien tidak bisa memilih peran petugas; admin tidak mengakses diagnosis/resep/konseling | Uji penolakan lintas peran & lintas pasien | Belum (M04–M05) |
| SEC-08 | Keamanan | Validasi format, panjang, rentang nilai, dan jadwal pada batas input; kegagalan simpan ditangani jujur | Uji input tidak valid & simulasi kegagalan storage | Belum (M04–M05) |
| SEC-09 | Keamanan | Tinjau sumber/versi paket dan commit `pubspec.lock` agar versi dependensi konsisten | Cek `pub-outdated.txt` & `pubspec.lock` | ✅ M01 (baseline) |
| SEC-10 | Keamanan | Obfuscation pada build release dengan simbol debug terpisah dan tidak masuk Git | Cek `build-release.txt` & `apk-sha256.txt` | ✅ M01 (baseline) |

---

## 4. Batasan Sistem

- Target platform adalah **Android (minSdk 24+)**; rilis dan pengujian iOS tidak dikerjakan (sesuai *Won't* di charter).
- Pada tahap M01–M04, aplikasi berjalan **offline menggunakan data sintetis lokal** (tanpa izin `INTERNET` pada APK release); integrasi backend **Supabase Free Tier** dilakukan pada M05.
- Tidak mencakup integrasi SSO kampus, BPJS, sistem rumah sakit eksternal, pembayaran daring, maupun diagnosis medis otomatis.
- Aplikasi adalah prototipe akademik dengan data sintetis dan belum digunakan untuk data pasien nyata tanpa persetujuan resmi pihak klinik dan unit TI kampus.

---

## 5. Asumsi

- Pengguna uji (5 pengguna simulasi pada perangkat Android) memahami alur pendaftaran poli dan penggunaan PIN 4 digit untuk membuka data sensitif.
- Petugas klinik (dokter, konselor, perawat, admin) menggunakan akun dengan peran yang telah ditetapkan, bukan pendaftaran mandiri sebagai petugas.
- Koneksi internet stabil tersedia saat pengujian pembaruan antrean ≤ 3 detik pada fase integrasi backend (M05).
