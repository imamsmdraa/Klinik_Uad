# Traceability Matrix — Klinik UAD

**Versi:** 1.0  
**Tanggal:** 2026-12-09

---

## Tabel 1: Kebutuhan Fungsional

| ID FR | Deskripsi Singkat | User Story | Use Case | Layar (Figma) | Status M04 | Test ID |
|---|---|---|---|---|---|---|
| FR-01 | Booking poli, dokter, jadwal, dan pemantauan nomor antrean | US-01 | UC1 (Booking Poli & Pantau Antrean), UC7 (Validasi Form Booking) | BookingPage, QueuePage (TBD M03) | Belum | T-01 |
| FR-02 | Akses riwayat kunjungan, diagnosis, alergi, dan resep dengan verifikasi PIN & peran | US-02 | UC2 (Lihat Riwayat Kesehatan), UC6 (Verifikasi PIN Rekam Medis) | MedicalRecordPage (TBD M03) | Belum | T-02 |
| FR-03 | Pengingat lokal minum obat dan jadwal kontrol (default nonaktif) | US-03 | UC3 (Atur Pengingat Obat & Kontrol) | MedicationReminderPage (TBD M03) | Belum | T-03 |
| FR-04 | Pengajuan sesi konseling / konsultasi awal dengan akses terbatas | US-04 | UC4 (Ajukan Konseling / Konsultasi) | ConsultationPage (TBD M03) | Belum | T-04 |
| FR-05 | Profil kesehatan dan kartu pasien digital untuk check-in | US-05 | UC5 (Lihat Profil & Kartu Pasien) | ProfilePage, DigitalMedicalCardPage (TBD M03) | Belum | T-05 |
| FR-06 | Autentikasi berbasis peran, kebijakan privasi, dan persetujuan pengguna | US-06 | UC10 (Lihat Kebijakan Privasi) | IntroPage, LoginPage, RegisterPage (TBD M03) | Belum | T-06 |
| FR-07 | Hapus semua data uji lokal dalam ≤ 2 ketukan + konfirmasi | US-PRV-03 | UC8 (Hapus Semua Data Lokal) | ProfilePage / Privasi & Data (TBD M03) | Belum | T-07 |
| FR-08 | Ekspor salinan riwayat kesehatan pribadi ke JSON/CSV tanpa data rahasia | US-PRV-04 | UC9 (Ekspor Riwayat Kesehatan) | MedicalRecordPage / Privasi & Data (TBD M03) | Belum | T-08 |

> Kolom "Layar (Figma)" mengacu pada halaman prototipe saat ini dan akan dilengkapi dengan nama frame Figma final pada M03. Kolom "Status M04" diperbarui saat implementasi dan pengujian M04 selesai.

---

## Tabel 2: Kebutuhan Non-Fungsional Kritis

| ID NFR | Kategori | Deskripsi | Cara Verifikasi | Berlaku di | Status |
|---|---|---|---|---|---|
| PRV-01 | Privasi | Data sintetis lokal; tanpa GPS, kontak, kamera, biometrik mentah, atau NIK pada M01–M04 | Cek izin APK & dokumen R1/R6 | M01–M05 | ✅ M01 (baseline) |
| PRV-02 | Privasi | Tanpa SDK analitik/iklan pihak ketiga | Tinjau `pubspec.yaml` & `pubspec.lock` | M01–M05 | ✅ M01 (baseline) |
| PRV-03 | Privasi | Hapus semua data uji lokal ≤ 2 ketukan + konfirmasi tanpa CS | Uji manual: Privasi & Data → Hapus → Konfirmasi | M04–M05 | Belum |
| PRV-04 | Privasi | Ekspor riwayat kesehatan pribadi format portabel tanpa data pasien lain/token/hash PIN | Uji ekspor file JSON/CSV & inspeksi isi | M04–M05 | Belum |
| PRV-05 | Privasi | Kebijakan privasi dapat dibuka sebelum memberi data | Uji alur onboarding/login | M03–M05 | Belum |
| PRV-06 | Privasi | Pembaruan profil & ajuan koreksi diagnosis/resep tercatat | Uji simulasi update profil & ajuan koreksi | M04–M05 | Belum |
| UX-01 | UX | Audit R5 tiap milestone dan tinjauan lintas anggota | Cek hasil audit R5 & bukti review | M01–M05 | Belum |
| UX-02 | UX | Pengingat opsional default MATI; dapat dimatikan tanpa menghapus rekam medis | Uji toggle default & pembatalan notifikasi | M04–M05 | Belum |
| UX-03 | UX | Teks ≥ 14sp, kontras AA, label aksesibilitas pada kontrol utama | Audit Figma (M03) & uji aksesibilitas (M04) | M03–M05 | Belum |
| UX-04 | UX | Pelabelan jujur prototipe, data sintetis, dan simulasi | Inspeksi teks UI & dokumentasi | M01–M05 | ✅ M01 (baseline) |
| SEC-01 | Keamanan | Token, hash PIN, salt disimpan di `flutter_secure_storage` | Code review `SecureStorageService` & uji storage native | M01, M04–M05 | ✅ M01 (baseline kode) |
| SEC-02 | Keamanan | PIN PBKDF2-HMAC-SHA256 (120.000 iterasi, salt 16 byte, lockout 5× / 30 dtk) | Unit test `pin_service_test.dart` & uji manual | M01, M05 | ✅ M01 (baseline kode) |
| SEC-03 | Keamanan | `allowBackup=false`, `avoid_print`, tidak mencetak data sensitif | Cek `apk-manifest.txt`, `flutter-analyze.txt` | M01 | ✅ M01 |
| SEC-04 | Keamanan | Rahasia/signing dikecualikan dari repo & riwayat Git | Cek `.gitignore` & `source-review.txt` | M01–M05 | ✅ M01 (baseline) |
| SEC-05 | Keamanan | HTTP dilarang via `network_security_config`; wajib HTTPS saat M05 | Cek `apk-network-config.txt` | M01, M05 | ✅ M01 (konfigurasi) |
| SEC-06 | Keamanan | APK release M01–M04 tanpa izin `INTERNET` | Cek `apk-permissions.txt` | M01–M04 | ✅ M01 |
| SEC-07 | Keamanan | Pembatasan akses per peran & pemilik data; admin tidak melihat diagnosis/resep | Uji penolakan lintas peran & lintas pasien | M04–M05 | Belum |
| SEC-08 | Keamanan | Validasi input pada batas penerimaan & penanganan gagal simpan | Uji input tidak valid & simulasi error storage | M04–M05 | Belum |
| SEC-09 | Keamanan | Tinjauan dependensi & commit `pubspec.lock` | Cek `pub-outdated.txt` & `pubspec.lock` | M01–M05 | ✅ M01 (baseline) |
| SEC-10 | Keamanan | Obfuscation pada build release dengan simbol debug terpisah | Cek `build-release.txt` & `apk-sha256.txt` | M01, M04–M05 | ✅ M01 (baseline) |

---

## Tabel 3: Sequence Diagram → Method

| Skenario | Pesan dalam diagram | Method Dart yang akan dibuat / dipakai | File |
|---|---|---|---|
| Skenario 1 | `BP ->> CP : createBooking(appointment)` | `ClinicProvider.createBooking()` | `lib/providers/clinic_provider.dart` (M04) |
| Skenario 1 | `CP ->> CR : createAppointment(appointment)` | `InMemoryClinicRepository.createAppointment()` | `lib/repositories/clinic_repository.dart` |
| Skenario 1 | `CP ->> CP : notifyListeners()` | Dipanggil setelah mutasi daftar booking | `lib/providers/clinic_provider.dart` (M04) |
| Skenario 2 | `MR ->> MP : loadRecords(role, targetPatientId)` | `MedicalProvider.loadRecords()` | `lib/providers/medical_provider.dart` (M04) |
| Skenario 2 | `MR ->> PS : validateStoredPin(pin)` | `PinService.validateStoredPin()` | `lib/services/pin_service.dart` |
| Skenario 2 | `PS ->> SS : read('klinik_pin_v1')` | `SecureStorageService.read()` | `lib/services/secure_storage_service.dart` |
| Skenario 2 | `MP ->> R : getAll()` | `InMemoryMedicalRecordRepository.getAll()` | `lib/repositories/in_memory_medical_record_repository.dart` |
| Skenario 2 (PRV-03) | `MedicalProvider.clearAll()` | `MedicalRecordRepository.clear()` & `SecureStorageService.deleteAll()` | `lib/repositories/in_memory_medical_record_repository.dart`, `lib/services/secure_storage_service.dart` |
