# Diagram Alur Lengkap Proyek — Aplikasi Klinik UAD

Dokumen ini menyajikan alur kerja proyek **Klinik UAD** secara menyeluruh dari awal aplikasi dijalankan hingga seluruh fitur utama, keamanan data, dan arsitektur sistemnya.

---

## 1. Alur Keseluruhan Aplikasi (End-to-End)

Diagram berikut menggambarkan perjalanan lengkap mulai dari inisialisasi aplikasi (`main.dart`), gerbang autentikasi, navigasi utama 5 tab, hingga keluar dari akun.

```mermaid
flowchart TD
    START(["Mulai Aplikasi - main.dart"]) --> INIT["WidgetsFlutterBinding.ensureInitialized"]
    INIT --> CFG["Validasi Konfigurasi - AppConfig.validate"]
    CFG --> MODE{"Mode USE_REMOTE?"}
    MODE -- "true (Belum Tersedia M01)" --> ERR["UnsupportedError - Backend M05"]
    MODE -- "false (Offline M01)" --> APP["ProviderScope & KlinikUadApp - Tema Poppins"]
    APP --> INTRO["Halaman Intro - /intro"]

    INTRO -- "Ketuk Masuk" --> LOGIN["Halaman Masuk - /login"]
    INTRO -- "Ketuk Buat Akun" --> REG["Halaman Daftar Akun - /register"]

    REG -- "Validasi & Simpan Akun Lokal" --> LOGIN
    LOGIN -- "Autentikasi Berhasil" --> SETUSER["Simpan Akun Aktif - currentUserProvider"]
    SETUSER --> HOME["Shell Utama - HomePage /"]

    subgraph NAV ["Navigasi Utama - ResponsiveNavigationScaffold (5 Tab)"]
        T1["Tab 1: Beranda"]
        T2["Tab 2: Janji Temu - BookingPage"]
        T3["Tab 3: Rekam Medis - MedicalRecordPage"]
        T4["Tab 4: Pengingat Obat - MedicationReminderPage"]
        T5["Tab 5: Profil - ProfilePage"]
    end

    HOME --> T1
    HOME --> T2
    HOME --> T3
    HOME --> T4
    HOME --> T5

    T1 -- "Ketuk Tiket Antrean" --> QUEUE["Halaman Antrean - QueuePage"]
    T1 -- "Ketuk Konseling" --> CONS["Halaman Konseling - ConsultationPage"]
    T1 -- "Ketuk Kartu QR / Kartu Digital" --> CARD["Kartu Pasien Digital 3D - DigitalMedicalCardPage"]
    T2 -- "Konfirmasi & Lihat Tiket" --> QUEUE
    T5 -- "Buka Kartu Pasien Digital" --> CARD
    T5 -- "Ganti Akun Demo" --> SETUSER
    T5 -- "Keluar dari Akun" --> LOGOUT{"Konfirmasi Keluar?"}
    LOGOUT -- "Ya" --> INTRO
    LOGOUT -- "Batal" --> T5
```

---

## 2. Alur Autentikasi, Daftar Akun & Akun Demo

Sistem autentikasi lokal ([demo_auth_service.dart](lib/services/demo_auth_service.dart)) mendukung 5 akun demo lintas peran (Mahasiswa, Dosen, Staf, Dokter) serta pendaftaran akun baru di memori sesi.

```mermaid
flowchart TD
    L["Halaman Masuk - LoginPage"] --> OPT{"Pilih Cara Masuk"}

    OPT -- "Input Manual" --> FORM["Isi Nama Pengguna atau Email & Kata Sandi"]
    OPT -- "Chip Akses Cepat" --> AUTOFILL["Isi Form Otomatis dari Akun Demo"]
    OPT -- "Lihat Semua (5 Akun)" --> SHEET["BottomSheet Daftar 5 Akun Demo"]

    AUTOFILL --> FORM
    FORM --> VAL{"Validasi Form & DemoAuthRepository.authenticate"}
    VAL -- "Tidak Cocok" --> ERRMSG["Tampilkan Pesan Kesalahan di Form"]
    ERRMSG --> L
    VAL -- "Cocok" --> ACTIVE["Update currentUserProvider"]

    SHEET -- "Ketuk Pilih" --> ACTIVE

    R["Halaman Daftar - RegisterPage"] --> RFORM["Isi Nama, Email, Kata Sandi & Konfirmasi"]
    RFORM --> RVAL{"Validasi Formulir"}
    RVAL -- "Tidak Valid" --> RERR["Tampilkan Error per Field"]
    RERR --> R
    RVAL -- "Valid" --> RREG["DemoAuthRepository.register - Simpan ke Memori"]
    RREG --> L

    ACTIVE --> SYNC["Seluruh Halaman Sinkron dengan Profil Akun Aktif"]
```

> [!TIP]
> Daftar lengkap 5 kredensial akun demo beserta profil medis dan antrean simulasinya tersimpan di [akun_demo.md](akun_demo.md).

---

## 3. Alur Layanan Klinis Utama

Diagram ini merinci interaksi pengguna pada fitur **Pendaftaran Dokter**, **Pemantauan Antrean**, **Pengingat Minum Obat**, dan **Konseling Psikologi**.

```mermaid
flowchart LR
    subgraph BOOK ["1. Pendaftaran Dokter & Antrean"]
        B1["Cari Dokter / Saring Poli"] --> B2["Pilih Tanggal & Dokter Aktif"]
        B2 --> B3["Pilih Jam Praktik Pagi / Siang / Sore"]
        B3 --> B4["BottomSheet Konfirmasi Janji"]
        B4 --> B5["Dialog Berhasil & Nomor Antrean"]
        B5 --> Q1["QueuePage: Pantau Antrean & 5 Tahapan"]
        Q1 --> Q2["Segarkan / Ubah Jadwal / Batalkan"]
    end

    subgraph MED ["2. Pengingat Minum Obat"]
        M1["Lihat Cincin Kepatuhan Hari Ini"] --> M2["Filter: Hari Ini / Terjadwal / Riwayat"]
        M2 --> M3["Ketuk Minum / Sudah untuk Ubah Status"]
        M1 --> M4["Ketuk + Tambah Pengingat Mandiri"]
        M4 --> M5["Simpan Obat Baru ke Daftar"]
    end

    subgraph PSY ["3. Konseling & Psikologi"]
        C1["Tab Daftar Psikolog Berlisensi"] --> C2["Ketuk Mulai Konsultasi"]
        C2 --> C3["Tab Sesi Obrolan Aktif"]
        C3 --> C4["Kirim Pesan / Pilih Balasan Cepat"]
    end
```

---

## 4. Alur Keamanan PIN Rekam Medis Elektronik (`PinService`)

Tab **Rekam Medis** menerapkan proteksi keamanan tinggi sesuai baseline M01 menggunakan **PBKDF2-HMAC-SHA256 (120.000 iterasi)**, salt acak 16-byte, batas percobaan, serta kunci otomatis (*auto-lock*).

```mermaid
flowchart TD
    OPEN["Buka Tab Rekam Medis"] --> LOAD["Cek PinService.isPinEnabled di SecureStorage"]
    LOAD -- "Storage Error" --> SERR["Tampilkan Error & Tombol Coba Lagi"]
    LOAD -- "Belum Ada PIN" --> SETUP1["Layar Buat PIN 4 Digit - Input Pertama"]
    SETUP1 --> SETUP2["Konfirmasi Ulang PIN 4 Digit"]
    SETUP2 --> MATCH{"PIN Pertama == Konfirmasi?"}
    MATCH -- "Tidak Sama" --> MERR["Reset & Tampilkan Pesan Tidak Sama"]
    MERR --> SETUP1
    MATCH -- "Sama" --> HASHNEW["Hash PBKDF2 120.000 Iterasi + Salt 16-byte"]
    HASHNEW --> SAVEPIN["Simpan Terenkripsi di FlutterSecureStorage"]
    SAVEPIN --> VERIFY

    LOAD -- "PIN Sudah Ada" --> VERIFY["Layar Kunci PIN 4 Digit"]
    VERIFY --> INPUT["Pengguna Masukkan 4 Digit PIN"]
    INPUT --> LOCKCHK{"Sedang Terkunci Lockout?"}
    LOCKCHK -- "Ya" --> WAIT["Tampilkan Sisa Detik Tunggu - 30 Detik"]
    WAIT --> VERIFY
    LOCKCHK -- "Tidak" --> CHECK["Verifikasi Hash - constantTimeEquals"]
    CHECK -- "Salah & < 5 Kali" --> FAIL["Tambah Counter Percobaan & Tampilkan Error"]
    FAIL --> VERIFY
    CHECK -- "Salah ke-5" --> LOCK30["Aktifkan Lockout 30 Detik"]
    LOCK30 --> WAIT
    CHECK -- "Benar" --> FETCH["Ambil Data dari MedicalRecordRepository"]
    FETCH --> EMR["Tampilkan Riwayat Rekam Medis, Filter Tahun & Pencarian"]

    EMR -- "Pindah Tab / App ke Background / Tombol Kunci" --> AUTOLOCK["Kunci Otomatis & Bersihkan Memori Rekam Medis"]
    AUTOLOCK --> VERIFY
```

---

## 5. Alur Arsitektur, State Management & Pengujian

Diagram ini menjelaskan bagaimana lapisan UI, state management Riverpod, layanan lokal, dan pengujian otomatis saling terhubung dalam proyek saat ini (M01 Offline-First).

```mermaid
flowchart LR
    subgraph UI ["Lapisan Presentasi - lib/features & lib/shared"]
        PAGES["Halaman Fitur - Auth, Home, Booking, Queue, EMR, Reminder, Consultation, Profile"]
        DESIGN["Tema & Visual - Poppins, AppColors, AppShadows, HealthVisuals"]
    end

    subgraph STATE ["Manajemen State - lib/providers"]
        P1["currentUserProvider"]
        P2["demoAuthRepositoryProvider"]
        P3["medicalRecordRepositoryProvider"]
        P4["pinServiceProvider & secureStorageProvider"]
    end

    subgraph DATA ["Layanan & Repositori - lib/services & lib/repositories"]
        AUTH["DemoAuthRepository - 5 Akun Demo + Registrasi"]
        REPO["InMemoryMedicalRecordRepository - Data Sintetis EMR"]
        PIN["PinService - PBKDF2-HMAC-SHA256 & Lockout"]
        SEC[("FlutterSecureStorage - Enkripsi Perangkat")]
    end

    subgraph TEST ["Verifikasi & Kepatuhan - test/ & docs/"]
        WT["widget_test.dart - Pengujian UI & Navigasi"]
        PT["pin_service_test.dart - Pengujian Keamanan Kriptografi"]
    end

    DESIGN --> PAGES
    PAGES --> P1
    PAGES --> P2
    PAGES --> P3
    PAGES --> P4

    P2 --> AUTH
    P3 --> REPO
    P4 --> PIN
    PIN --> SEC

    WT -. "Uji Alur UI" .-> PAGES
    PT -. "Uji Hash & Lockout" .-> PIN
```

---

## 6. Ringkasan Peta Modul & File Utama

| Tahap / Modul | Fungsi Utama | File Kunci |
|---|---|---|
| **Inisialisasi & Routing** | Validasi konfigurasi, tema Poppins, peta rute | [main.dart](lib/main.dart), [app_config.dart](lib/core/app_config.dart), [app_router.dart](lib/routes/app_router.dart) |
| **Desain & Visual** | Palet hijau zamrud, font Poppins offline, grafik kurva & cincin progres | [app_theme.dart](lib/config/app_theme.dart), [app_colors.dart](lib/shared/theme/app_colors.dart), [health_visuals.dart](lib/shared/widgets/health_visuals.dart) |
| **Autentikasi & Akun Demo** | Masuk, daftar lokal, 5 akun demo lintas peran | [intro_page.dart](lib/features/auth/presentation/pages/intro_page.dart), [login_page.dart](lib/features/auth/presentation/pages/login_page.dart), [demo_auth_service.dart](lib/services/demo_auth_service.dart), [akun_demo.md](akun_demo.md) |
| **Beranda & Layanan Klinis** | Dashboard bento, pendaftaran dokter, antrean langsung, obat, konseling | [home_page.dart](lib/features/home/presentation/pages/home_page.dart), [booking_page.dart](lib/features/appointment/presentation/pages/booking_page.dart), [queue_page.dart](lib/features/appointment/presentation/pages/queue_page.dart), [medication_reminder_page.dart](lib/features/reminder/presentation/pages/medication_reminder_page.dart), [consultation_page.dart](lib/features/consultation/presentation/pages/consultation_page.dart) |
| **Rekam Medis & Keamanan** | Proteksi PIN PBKDF2, auto-lock, penyimpanan aman | [medical_record_page.dart](lib/features/medical_record/presentation/pages/medical_record_page.dart), [pin_service.dart](lib/services/pin_service.dart), [secure_storage_service.dart](lib/services/secure_storage_service.dart) |
| **Profil & Kartu Digital** | Biometrik, ganti akun demo, kartu pasien 3D QR, keluar | [profile_page.dart](lib/features/profile/presentation/pages/profile_page.dart), [digital_medical_card_page.dart](lib/features/profile/presentation/pages/digital_medical_card_page.dart) |
| **Pengujian Otomatis** | 17 tes widget & keamanan kriptografi PIN | [widget_test.dart](test/widget_test.dart), [pin_service_test.dart](test/pin_service_test.dart) |
