# Class Diagram — Klinik UAD

**Versi:** 1.0  
**Tanggal:** 2026-12-09

Diagram ini mendefinisikan struktur model data, enumerasi status, kontrak repository, provider state, dan layanan keamanan yang selaras dengan kode Dart di `lib/` (M01) serta menjadi acuan implementasi penuh pada M04.

```mermaid
classDiagram
    class MedicalRecord {
        +String id
        +String patientId
        +DateTime date
        +String clinic
        +String doctor
        +String diagnosis
        +String symptoms
        +String vitalSigns
        +List~String~ prescriptions
        +String labResults
        +ConsultationStatus status
    }

    class ClinicAppointment {
        +String id
        +String patientName
        +String studentId
        +String clinicType
        +String doctorName
        +String queueNumber
        +DateTime appointmentDate
        +AppointmentStatus status
        +DateTime createdAt
        +fromJson(Map) ClinicAppointment$
        +toJson() Map
    }

    class ConsultationStatus {
        <<enumeration>>
        SCHEDULED
        IN_PROGRESS
        DONE
    }

    class AppointmentStatus {
        <<enumeration>>
        MENUNGGU
        DILAYANI
        SELESAI
        DIBATALKAN
    }

    class UserRole {
        <<enumeration>>
        PASIEN
        DOKTER
        PERAWAT
        ADMIN
    }

    class MedicalRecordRepository {
        <<interface>>
        +getAll() Future~List~MedicalRecord~~
        +add(MedicalRecord) Future~void~
        +update(MedicalRecord) Future~void~
        +remove(String) Future~void~
        +clear() Future~void~
    }

    class ClinicRepository {
        <<interface>>
        +getAppointments() Future~List~ClinicAppointment~~
        +getAppointmentById(String) Future~ClinicAppointment?~
        +createAppointment(ClinicAppointment) Future~ClinicAppointment~
        +updateAppointmentStatus(String, String) Future~bool~
        +getCurrentQueueNumber(String) Future~String~
    }

    class MedicalProvider {
        -MedicalRecordRepository _repo
        -PinService _pinService
        -List~MedicalRecord~ _records
        +loadRecords(UserRole, String) Future~void~
        +addRecord(MedicalRecord) Future~void~
        +clearAll() Future~void~
        +notifyListeners() void
    }

    class ClinicProvider {
        -ClinicRepository _repo
        -List~ClinicAppointment~ _appointments
        +createBooking(ClinicAppointment) Future~void~
        +refreshQueue(String) Future~String~
        +notifyListeners() void
    }

    class PinService {
        -SecureStorageService _storageService
        +isPinEnabled() Future~bool~
        +setupNewPin(String) Future~void~
        +validateStoredPin(String) Future~bool~
        +removePin(String) Future~void~
    }

    class SecureStorageService {
        +write(String, String) Future~void~
        +read(String) Future~String?~
        +delete(String) Future~void~
        +deleteAll() Future~void~
    }

    MedicalRecord "1" --> "1" ConsultationStatus : memiliki status
    ClinicAppointment "1" --> "1" AppointmentStatus : memiliki status
    MedicalProvider "1" --> "1" MedicalRecordRepository : menggunakan
    MedicalProvider "1" --> "0..*" MedicalRecord : mengelola
    MedicalProvider "1" --> "1" PinService : memverifikasi PIN
    MedicalProvider ..> UserRole : memeriksa peran
    ClinicProvider "1" --> "1" ClinicRepository : menggunakan
    ClinicProvider "1" --> "0..*" ClinicAppointment : mengelola
    PinService "1" --> "1" SecureStorageService : menyimpan hash
```

## Catatan Penyelarasan dengan Kode `lib/`

| Class di Diagram | Lokasi File Dart | Status di Repo |
|---|---|---|
| `MedicalRecord` | `lib/models/medical_record.dart` | Sudah ada (M01 masih memakai `String date` & `String status`; migrasi ke `DateTime` & `ConsultationStatus` di M04) |
| `ClinicAppointment` | `lib/models/clinic_appointment.dart` | Sudah ada (`status` masih `String`; migrasi ke `AppointmentStatus` di M04) |
| `MedicalRecordRepository` | `lib/repositories/medical_record_repository.dart` | Sudah ada dengan 5 method (`getAll`, `add`, `update`, `remove`, `clear`) |
| `ClinicRepository` | `lib/repositories/clinic_repository.dart` | Sudah ada beserta `InMemoryClinicRepository` |
| `MedicalProvider` / `ClinicProvider` | `lib/providers/app_providers.dart` | M01 baru menyediakan provider DI Riverpod; class `ChangeNotifier` / state notifier penuh disiapkan untuk M04 |
| `PinService` | `lib/services/pin_service.dart` | Sudah ada (PBKDF2 120.000 iterasi + lockout 5 percobaan / 30 detik) |
| `SecureStorageService` | `lib/services/secure_storage_service.dart` | Sudah ada (`FlutterSecureStorage`) |
