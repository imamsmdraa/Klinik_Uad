# User Stories — Klinik UAD

**Versi:** 1.0  
**Terakhir diperbarui:** 2026-12-09  
**Sumber:** `docs/00-charter.md` (Scope MoSCoW) dan `docs/01-compliance/requirements-catalog.md`

---

## US-01 · Booking Poli dan Pantau Antrean

**Prioritas:** Must  
**Req ID:** FR-01

> Sebagai **pasien (sivitas akademika UAD)**,  
> saya ingin **memilih poli, dokter, dan jadwal kunjungan serta memantau nomor antrean secara langsung**,  
> agar **saya bisa mendaftar layanan klinik tanpa antre manual yang lama dan tahu giliran saya dipanggil**.

**Acceptance Criteria:**

```gherkin
Given pasien membuka halaman Booking Poli
When  pasien memilih poli, dokter, dan tanggal kunjungan yang valid lalu mengetuk Konfirmasi Booking
Then  sistem menyimpan janji temu dan menghasilkan nomor antrean (misalnya A-005)
  And nomor antrean dan posisi giliran tampil di halaman Antrean
  And muncul notifikasi singkat "Booking berhasil dibuat"
```

---

## US-02 · Akses Riwayat Kesehatan Terproteksi PIN

**Prioritas:** Must  
**Req ID:** FR-02

> Sebagai **pasien Klinik UAD**,  
> saya ingin **melihat riwayat kunjungan, diagnosis, resep, dan alergi saya setelah memverifikasi PIN**,  
> agar **informasi medis pribadi saya tetap terlindungi dari akses orang lain**.

**Acceptance Criteria:**

```gherkin
Given pasien membuka halaman Rekam Medis
When  pasien memasukkan PIN 4 digit yang benar
Then  sistem menampilkan daftar riwayat kunjungan, diagnosis, gejala, tanda vital, dan resep milik pasien tersebut
  And data pasien lain tidak dapat diakses
  And jika PIN salah sebanyak 5 kali berturut-turut, akses dikunci sementara selama 30 detik
```

---

## US-03 · Atur Pengingat Obat dan Jadwal Kontrol

**Prioritas:** Must  
**Req ID:** FR-03

> Sebagai **pasien Klinik UAD**,  
> saya ingin **mengaktifkan atau mematikan pengingat lokal untuk jadwal minum obat dan kontrol**,  
> agar **saya tidak melewatkan dosis obat maupun jadwal pemeriksaan lanjutan sesuai kendali saya sendiri**.

**Acceptance Criteria:**

```gherkin
Given pasien membuka halaman Pengingat Obat & Kontrol (status default pengingat: MATI)
When  pasien menambahkan jadwal obat/kontrol dan mengaktifkan pengingat
Then  pengingat tersimpan dan notifikasi lokal dijadwalkan sesuai waktu yang dipilih
  And ketika pasien mematikan pengingat, notifikasi dibatalkan tanpa menghapus rekam medis
```

---

## US-04 · Ajukan Konseling atau Konsultasi Awal

**Prioritas:** Must  
**Req ID:** FR-04

> Sebagai **pasien Klinik UAD**,  
> saya ingin **mengajukan sesi konseling atau konsultasi awal secara tertutup**,  
> agar **keluhan awal saya hanya dibaca oleh dokter atau konselor yang berwenang**.

**Acceptance Criteria:**

```gherkin
Given pasien membuka halaman Konsultasi Awal
When  pasien mengisi keluhan utama, memilih layanan konseling/konsultasi, dan mengetuk Kirim Pengajuan
Then  pengajuan tersimpan dengan status terjadwal/menunggu tinjauan
  And isi keluhan hanya dapat diakses oleh pasien pemilik data dan dokter/konselor terkait, bukan admin
```

---

## US-05 · Lihat Profil Kesehatan dan Kartu Pasien Digital

**Prioritas:** Must  
**Req ID:** FR-05

> Sebagai **pasien Klinik UAD**,  
> saya ingin **melihat profil kesehatan dasar dan kartu pasien digital saya**,  
> agar **proses check-in di klinik menjadi lebih cepat dan data alergi atau golongan darah mudah ditunjukkan**.

**Acceptance Criteria:**

```gherkin
Given pasien sudah masuk ke aplikasi
When  pasien membuka halaman Profil dan mengetuk Kartu Pasien Digital
Then  sistem menampilkan identitas sivitas, golongan darah, alergi, dan kode/nomor pasien untuk check-in
  And pasien dapat memperbarui data profil kesehatan miliknya sendiri
```

---

## US-06 · Autentikasi Peran dan Kebijakan Privasi

**Prioritas:** Must  
**Req ID:** FR-06

> Sebagai **pengguna aplikasi (pasien maupun petugas klinik)**,  
> saya ingin **masuk sesuai peran saya dan membaca kebijakan privasi sebelum memberikan data**,  
> agar **hak akses fitur sesuai kewenangan dan saya memahami bagaimana data kesehatan diproses**.

**Acceptance Criteria:**

```gherkin
Given pengguna membuka aplikasi sebelum memasukkan data pribadi
When  pengguna membuka tautan Kebijakan Privasi dan memilih peran/akun yang sah saat masuk
Then  sistem menampilkan informasi pengelola, tujuan pemrosesan, retensi, hak pengguna, dan kontak resmi
  And sistem hanya menampilkan menu dan data sesuai peran pengguna
  And pasien tidak dapat mengubah perannya sendiri menjadi petugas
```

---

## US-PRV-03 · Hapus Semua Data Uji Lokal (WAJIB)

**Prioritas:** Must  
**Req ID:** PRV-03, FR-07

> Sebagai **pengguna aplikasi Klinik UAD**,  
> saya ingin **menghapus semua data uji lokal saya dari perangkat dalam maksimal 2 ketukan beserta konfirmasi**,  
> agar **data kesehatan, jadwal, dan PIN saya tidak tersimpan lagi di perangkat ini**.

**Acceptance Criteria:**

```gherkin
Given pengguna membuka menu Profil → Privasi & Data
When  pengguna mengetuk "Hapus Semua Data" lalu mengonfirmasi pada dialog konfirmasi
Then  semua data lokal (janji temu, rekam medis lokal, pengingat, token, dan PIN) terhapus dari penyimpanan perangkat
  And aplikasi kembali ke kondisi awal
  And muncul notifikasi "Semua data lokal berhasil dihapus"
```

---

## US-PRV-04 · Ekspor Riwayat Kesehatan Pribadi

**Prioritas:** Should  
**Req ID:** PRV-04, FR-08

> Sebagai **pasien Klinik UAD**,  
> saya ingin **mengekspor salinan riwayat kesehatan dan kunjungan saya dalam format portabel**,  
> agar **saya memiliki arsip pribadi di luar aplikasi tanpa membawa data rahasia sistem**.

**Acceptance Criteria:**

```gherkin
Given pasien sudah memverifikasi PIN pada menu Privasi & Data atau Rekam Medis
When  pasien memilih "Ekspor Riwayat Kesehatan"
Then  sistem menghasilkan file JSON/CSV berisi data milik pasien tersebut saja
  And file hasil ekspor tidak memuat data pasien lain, token sesi, maupun hash PIN
```
