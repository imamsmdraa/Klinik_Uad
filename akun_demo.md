# Daftar Akun Demo — Aplikasi Klinik UAD

File ini menyimpan kredensial **akun demo lokal (luring)** yang dapat langsung digunakan untuk masuk, pengujian fitur, maupun presentasi aplikasi **Klinik UAD**.

> **Catatan:** Data akun demo bersifat sintetis untuk keperluan prototipe dan demonstrasi (tidak terhubung ke data pasien sungguhan). Masuk aplikasi dapat menggunakan **Nama Pengguna** maupun **Email**.

---

## 1. Tabel Akun Demo

| No | Nama Lengkap | Peran / Status | Nama Pengguna | Email | Kata Sandi | Identitas | Fakultas / Unit |
|---|---|---|---|---|---|---|---|
| 1 | **Ahmad Nur Hidayat** | Mahasiswa Aktif | `ahmad` | `ahmad.hidayat@webmail.uad.ac.id` | `1234` | NIM: 2100018099 | Fakultas Teknologi Industri |
| 2 | **Siti Rahmawati** | Mahasiswa Aktif | `siti` | `siti.rahmawati@webmail.uad.ac.id` | `siti123` | NIM: 2200023104 | Fakultas Farmasi |
| 3 | **Dr. Budi Santoso, M.Kom.** | Dosen Tetap | `budi.dosen` | `budi.santoso@tif.uad.ac.id` | `dosen123` | NIY: 60120714 | Fakultas Teknologi Industri |
| 4 | **Dewi Lestari** | Tendik / Staf UAD | `dewi.staf` | `dewi.lestari@uad.ac.id` | `staf123` | NIPM: 19890412201501 | Biro Akademik & Admisi (BAA) |
| 5 | **dr. Alya Rahman** | Dokter Klinik UAD | `dokter.alya` | `alya.rahman@klinik.uad.ac.id` | `klinik123` | STR: 3421100124198765 | Klinik Pratama UAD Kampus 4 |

---

## 2. Detail Profil Kesehatan & Simulasi Antrean per Akun

### 1. Ahmad Nur Hidayat (`ahmad` / `1234`)
- **Program / Jabatan:** Informatika · S1 Reguler
- **Parameter Medis:** Gol. Darah `O+` · Tinggi `175 cm` · Berat `68 kg` · IMT `22.2 (Normal)`
- **Alergi:** Penisilin, Makanan Laut
- **Antrean Simulasi:** `A-12` — Poli Umum (`dr. Alya Rahman`, 10:30 WIB)

### 2. Siti Rahmawati (`siti` / `siti123`)
- **Program / Jabatan:** Farmasi · S1 Reguler
- **Parameter Medis:** Gol. Darah `A+` · Tinggi `162 cm` · Berat `54 kg` · IMT `20.6 (Normal)`
- **Alergi:** Debu rumah (Rhinitis Alergi)
- **Antrean Simulasi:** `B-05` — Poli Gigi (`drg. Dimas Prasetyo, Sp.KG`, 13:30 WIB)

### 3. Dr. Budi Santoso, M.Kom. (`budi.dosen` / `dosen123`)
- **Program / Jabatan:** Dosen Teknik Informatika
- **Parameter Medis:** Gol. Darah `B+` · Tinggi `172 cm` · Berat `74 kg` · IMT `25.0 (Ideal)`
- **Catatan Medis:** Hipertensi derajat 1 (rutin kontrol)
- **Antrean Simulasi:** `C-04` — Penyakit Dalam (`dr. Hendra Wicaksono, Sp.PD`, 09:00 WIB)

### 4. Dewi Lestari (`dewi.staf` / `staf123`)
- **Program / Jabatan:** Staf Administrasi Kampus 4
- **Parameter Medis:** Gol. Darah `AB+` · Tinggi `159 cm` · Berat `56 kg` · IMT `22.2 (Normal)`
- **Alergi:** Aspirin / NSAID tertentu
- **Antrean Simulasi:** `A-15` — Poli Umum (`dr. Alya Rahman`, 14:00 WIB)

### 5. dr. Alya Rahman (`dokter.alya` / `klinik123`)
- **Program / Jabatan:** Dokter Umum · Ruang 102
- **Parameter Medis:** Gol. Darah `O-` · Tinggi `165 cm` · Berat `58 kg` · IMT `21.3 (Normal)`
- **Status Praktik:** `A-08` — Poli Umum (Bertugas, 08:00 - 15:00 WIB)

---

## 3. Cara Menggunakan Akun Demo di Aplikasi

1. **Masuk Manual:** Ketik `nama pengguna` atau `email` beserta `kata sandi` dari tabel di atas pada halaman **Masuk**.
2. **Akses Cepat 1-Klik di Halaman Masuk:**
   - Ketuk chip akun di panel **Akses Cepat Akun Demo** untuk mengisi otomatis formulir masuk.
   - Atau ketuk **Lihat Semua (5)** lalu tekan tombol **Pilih** untuk langsung masuk tanpa mengetik ulang.
3. **Ganti Akun dari Halaman Profil:** Buka tab **Profil** → ketuk ikon **Ganti Akun Demo** di pojok kanan atas atau menu **Ganti Akun Demo** untuk langsung beralih profil.
4. **Daftar Akun Baru:** Halaman **Daftar Akun** juga mendukung pembuatan akun baru di memori aplikasi yang langsung dapat digunakan untuk masuk pada sesi berjalan.

---

## 4. PIN Keamanan Rekam Medis (Tab Rekam Medis)

- Rekam medis dilindungi menggunakan **PIN 4 digit** yang di-hash dengan **PBKDF2-HMAC-SHA256** (120.000 iterasi) melalui `PinService`.
- Saat pertama kali membuka tab **Rekam Medis** pada perangkat baru, aplikasi akan meminta Anda membuat PIN uji 4 digit baru (disarankan menggunakan PIN uji seperti `1234` atau `8246`, bukan PIN pribadi).
- Setelah 5 kali salah memasukkan PIN, akses akan dikunci sementara selama 30 detik sebagai proteksi keamanan.
