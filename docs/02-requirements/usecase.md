# Use Case Diagram — Klinik UAD

**Versi:** 1.0  
**Tanggal:** 2026-12-09

```mermaid
flowchart TB
    P(["👤 Pasien / Sivitas UAD"])
    ST(["👤 Petugas Klinik"])

    subgraph sys ["Klinik UAD System"]
        UC1(["UC-01: Booking Poli & Pantau Antrean"])
        UC2(["UC-02: Lihat Riwayat Kesehatan (PRV-07)"])
        UC3(["UC-03: Atur Pengingat Obat & Kontrol"])
        UC4(["UC-04: Ajukan Konseling / Konsultasi"])
        UC5(["UC-05: Lihat Profil & Kartu Pasien"])
        UC6(["UC-06: Verifikasi PIN Rekam Medis"])
        UC7(["UC-07: Validasi Form Booking"])
        UC8(["UC-08: Hapus Semua Data Lokal (PRV-03)"])
        UC9(["UC-09: Ekspor Riwayat Kesehatan (PRV-04)"])
        UC10(["UC-10: Lihat Kebijakan Privasi (PRV-05)"])
    end

    P  --> UC1 & UC2 & UC3 & UC4 & UC5 & UC8 & UC10
    ST --> UC1 & UC2 & UC4

    UC1 -->|include| UC7
    UC2 -->|include| UC6
    UC9 -.->|extend| UC2
```

## Penjelasan Relasi

| Relasi | Jenis | Alasan |
|---|---|---|
| Booking Poli & Pantau Antrean → Validasi Form Booking | `<<include>>` | Input poli, dokter, dan jadwal **selalu** divalidasi sebelum janji temu dan nomor antrean disimpan (SEC-08). |
| Lihat Riwayat Kesehatan → Verifikasi PIN Rekam Medis | `<<include>>` | Akses riwayat diagnosis, alergi, dan resep **selalu** memerlukan verifikasi PIN dan pemeriksaan peran (SEC-02, SEC-07). |
| Ekspor Riwayat Kesehatan ↗ Lihat Riwayat Kesehatan | `<<extend>>` | Ekspor salinan data ke JSON/CSV (PRV-04) bersifat **opsional** dan hanya dijalankan jika pasien memilih tombol ekspor saat mengakses riwayat kesehatannya. |

## Cakupan Use Case Wajib Topik Klinik

| Kebutuhan Wajib | Use Case Terkait |
|---|---|
| PRV-03 (Hapus Data) | `UC8` — Hapus Semua Data Lokal (≤ 2 ketukan + konfirmasi) |
| PRV-04 & PRV-07 (Lihat & Ekspor Riwayat Kesehatan) | `UC2` — Lihat Riwayat Kesehatan & `UC9` — Ekspor Riwayat Kesehatan |
| PRV-05 (Kebijakan Privasi) | `UC10` — Lihat Kebijakan Privasi (dapat dibuka sebelum memberi data) |
