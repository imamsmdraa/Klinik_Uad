# Sequence Diagram — Skenario 1: Booking Poli dan Simpan Janji Temu

**Topik:** Klinik UAD  
**Skenario:** Happy path — pasien berhasil membuat booking poli dan memperoleh nomor antrean  
**Requirement:** FR-01, US-01, SEC-08

```mermaid
sequenceDiagram
    actor U  as Pasien
    participant BP as BookingPage
    participant CP as ClinicProvider
    participant CR as InMemoryClinicRepository

    Note over U,CR: Skenario 1 — Booking Poli Sukses (FR-01, SEC-08)

    U  ->> BP : pilih poli (Poli Umum), dokter, jadwal, lalu ketuk Konfirmasi Booking
    BP ->> BP : _formKey.currentState!.validate()

    alt form valid (poli, dokter, dan tanggal terisi valid)
        BP ->> CP : createBooking(appointment)
        activate CP
        CP ->> CR : createAppointment(appointment)
        activate CR
        CR -->> CP : ClinicAppointment (dengan queueNumber)
        deactivate CR
        CP ->> CP : notifyListeners()
        deactivate CP
        CP -->> BP : state antrean diperbarui
        BP -->> U : SnackBar "Booking berhasil dibuat" + tampilkan QueuePage
    else form tidak valid
        BP -->> U : pesan error validasi di bawah field yang belum lengkap
    end
```

## Analisis Relasi Diagram → Kode

| Pesan dalam diagram | Method Dart yang akan dibuat / dipakai | File |
|---|---|---|
| `BP ->> CP : createBooking(appointment)` | `ClinicProvider.createBooking()` | `lib/providers/clinic_provider.dart` (rencana M04) |
| `CP ->> CR : createAppointment(appointment)` | `InMemoryClinicRepository.createAppointment()` | `lib/repositories/clinic_repository.dart` |
| `CP ->> CP : notifyListeners()` | Dipanggil setelah mutasi daftar janji temu | `lib/providers/clinic_provider.dart` (rencana M04) |
