# Sequence Diagram — Skenario 2: Akses Rekam Medis Ditolak (Peran Tidak Sesuai / PIN Gagal)

**Topik:** Klinik UAD  
**Skenario:** Keamanan & privasi — penegakan pembatasan peran dan verifikasi PIN saat mengakses rekam medis  
**Requirement:** SEC-07, SEC-02, FR-02, US-02

```mermaid
sequenceDiagram
    actor U  as Pengguna (Admin / Pasien Lain)
    participant MR as MedicalRecordPage
    participant MP as MedicalProvider
    participant PS as PinService
    participant SS as SecureStorageService
    participant R  as InMemoryMedicalRecordRepository

    Note over U,R: Skenario 2 — Penolakan Akses Rekam Medis (SEC-07, SEC-02)

    U  ->> MR : buka halaman Rekam Medis (target patientId)
    MR ->> MP : loadRecords(currentUserRole, targetPatientId)
    activate MP

    alt peran tidak berwenang (mis. ADMIN atau bukan pemilik data)
        Note right of MP: SEC-07: admin tidak boleh mengakses diagnosis/resep/konseling; pasien dilarang akses data pasien lain
        MP -->> MR : AccessDeniedException("Akses rekam medis ditolak")
        MR -->> U : tampilkan pesan "Akses ditolak: peran tidak berwenang"
    else peran berwenang (pasien pemilik data / dokter terkait)
        MR -->> U : tampilkan dialog input PIN 4 digit
        U  ->> MR : masukkan PIN 4 digit
        MR ->> PS : validateStoredPin(pin)
        activate PS
        PS ->> SS : read('klinik_pin_v1')
        SS -->> PS : record hash, salt, attempts, lockedUntil
        alt PIN salah (< 5 kali)
            Note right of PS: SEC-02: PBKDF2-HMAC-SHA256 + counter percobaan disimpan sebelum verifikasi
            PS ->> SS : write('klinik_pin_v1', attempts + 1)
            PS -->> MR : false
            MR -->> U : pesan error "PIN salah, silakan coba lagi"
        else PIN salah ke-5 (terkunci 30 detik)
            PS ->> SS : write('klinik_pin_v1', lockedUntil)
            PS -->> MR : PinLockedException(until)
            MR -->> U : pesan "Terlalu banyak percobaan. Coba lagi dalam 30 detik"
        else PIN benar
            PS -->> MR : true
            deactivate PS
            MP ->> R : getAll()
            R -->> MP : List~MedicalRecord~ (terfilter milik pasien)
            MP ->> MP : notifyListeners()
            MP -->> MR : daftar rekam medis tampil
        end
    end
    deactivate MP
```

## Analisis Relasi Diagram → Kode

| Pesan dalam diagram | Method Dart yang akan dibuat / dipakai | File |
|---|---|---|
| `MR ->> MP : loadRecords(role, targetPatientId)` | `MedicalProvider.loadRecords()` | `lib/providers/medical_provider.dart` (rencana M04) |
| `MR ->> PS : validateStoredPin(pin)` | `PinService.validateStoredPin()` | `lib/services/pin_service.dart` |
| `PS ->> SS : read('klinik_pin_v1')` | `SecureStorageService.read()` | `lib/services/secure_storage_service.dart` |
| `MP ->> R : getAll()` | `InMemoryMedicalRecordRepository.getAll()` | `lib/repositories/in_memory_medical_record_repository.dart` |

## Catatan Keamanan / Privasi

- **SEC-07:** Pemeriksaan peran dan kepemilikan data dijalankan sebelum repository mengembalikan rekam medis, sehingga peran `ADMIN` maupun pasien lain tidak pernah menerima isi diagnosis, resep, atau catatan konseling.
- **SEC-02:** `PinService.validateStoredPin()` memverifikasi PIN dengan PBKDF2-HMAC-SHA256 (120.000 iterasi, salt acak 16 byte) dan mengunci akses selama 30 detik setelah 5 kali percobaan gagal berturut-turut.
- **PRV-03 (terkait):** Saat pengguna menjalankan penghapusan semua data dari menu Privasi & Data, `MedicalProvider.clearAll()` memanggil `MedicalRecordRepository.clear()` dan `SecureStorageService.deleteAll()` agar rekam medis lokal maupun data PIN/token terhapus bersamaan.
