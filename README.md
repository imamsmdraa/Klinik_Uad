# Klinik UAD — Kelompok Klinik UAD

Topik: Klinik

Anggota:

- Naufal Adna Garibaldi — 2311016061
- Sagara Imam Samudra — 2300016062
- MHD Rafy Firdaus — 2311016055
- Mohamad Arief Gunadi — 2311016031

## Cara Menjalankan

```bash
flutter pub get
flutter run --dart-define-from-file=.env
```

*(Jika belum mengatur file `.env`, aplikasi tetap dapat dijalankan dengan `flutter run` — seluruh fitur utama tetap berjalan, dan Gemini API Key dapat diisi belakangan.)*

---

## Panduan Kolaborasi Tim: Konfigurasi Gemini API Key (`.env`)

Agar fitur **Asisten AI Kesehatan (Gemini)** dapat digunakan oleh semua anggota tim tanpa membocorkan API Key ke GitHub (*GitHub Push Protection*), ikuti langkah berikut:

### 1. Salin Template Environment
Setelah `git clone` atau `git pull`, buat file `.env` lokal dari template [`.env.example`](.env.example):

- **Linux / macOS:**
  ```bash
  cp .env.example .env
  ```
- **Windows (CMD / PowerShell):**
  ```powershell
  Copy-Item .env.example .env
  ```

### 2. Isi Gemini API Key pada File `.env`
Buka file `.env` yang baru dibuat, lalu tempel **Gemini API Key** yang dibagikan secara pribadi oleh pemilik proyek (melalui chat tim, **bukan** lewat commit GitHub):

```env
GEMINI_API_KEY=TEMPEL_GEMINI_API_KEY_DARI_TIM_DI_SINI
GEMINI_MODEL=gemini-3.5-flash-lite
```

> **Penting:** File `.env` sudah terdaftar di [`.gitignore`](.gitignore) sehingga tidak akan pernah ikut ter-commit atau ter-push ke GitHub. **Jangan** menuliskan API Key secara langsung di `lib/core/app_config.dart`.

### 3. Jalankan Aplikasi dengan File `.env`
- **Lewat Terminal:**
  ```bash
  flutter run --dart-define-from-file=.env
  ```
- **Build APK Release dengan `.env`:**
  ```bash
  flutter build apk --dart-define-from-file=.env
  ```
- **Opsi Pengaturan VS Code (`.vscode/launch.json` lokal):**
  Tambahkan `"toolArgs": ["--dart-define-from-file=.env"]` pada konfigurasi Flutter launch agar menekan **F5** otomatis memuat `.env`.

### 4. Alternatif Tanpa File `.env` (Langsung di Aplikasi)
Jika menjalankan tanpa `--dart-define-from-file=.env`, rekan tim juga dapat membuka **Beranda → Tanya Asisten AI → ketuk ikon kunci (🔑)** di pojok kanan atas, lalu menempelkan Gemini API Key. Kunci tersebut akan disimpan secara terenkripsi di perangkat lokal (`FlutterSecureStorage`).

---

## Dokumentasi & Referensi Proyek

- Akun demo offline & peran pengguna: [akun_demo.md](akun_demo.md)
- Diagram alur aplikasi lengkap: [diagram_alur.md](diagram_alur.md)
- Uji manual keamanan PIN M01: [Uji manual keamanan M01](docs/m01-security-testing.md)
- Bukti pemeriksaan teknis: [Bukti baseline](docs/01-compliance/evidence/README.md)
- Keputusan fondasi kode: [ADR 001](docs/adr/001-repository-pattern.md)

Baseline ini diuji dengan Flutter 3.47.7 / Dart 3.13.5, Android API 24 ke atas. Lockfile saat ini membutuhkan Dart ≥ 3.13.0 dan Flutter ≥ 3.38.4. Gunakan SDK yang memenuhi keduanya.

Sinkronisasi memakai ID Android dari main: `id.ac.uad.klinik_uad`. PIN lama dengan ID yang sama tetap berlaku; instalasi baru membuat PIN sendiri. Model/repository janji, dokumen desain, dan ADR anggota lain tetap tersedia. Enam register dan ID kepatuhan berpusat di `docs/01-compliance/`.

## Status Milestone

| Milestone       | Status       | Tag git              |
| --------------- | ------------ | -------------------- |
| M01 Inisiasi    | Selesai      | m01-initiation       |
| M02 Spesifikasi | Selesai      | m02-specificatiation |
| M03 Prototipe   | Dalam proses | -                    |
| M04 Frontend    | Dalam proses | -                    |
| M05 API         | Belum mulai  | -                    |
