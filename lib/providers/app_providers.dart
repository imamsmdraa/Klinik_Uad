import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/clinic_appointment.dart';
import '../models/demo_account.dart';
import '../repositories/firestore_medical_record_repository.dart';
import '../repositories/in_memory_medical_record_repository.dart';
import '../repositories/medical_record_repository.dart';
import '../services/demo_auth_service.dart';
import '../services/firebase_clinic_service.dart';
import '../services/gemini_ai_service.dart';
import '../services/pin_service.dart';
import '../services/secure_storage_service.dart';

final secureStorageProvider = Provider((_) => SecureStorageService());
final pinServiceProvider = Provider(
  (ref) => PinService(storageService: ref.watch(secureStorageProvider)),
);

final demoAuthRepositoryProvider = Provider<DemoAuthRepository>(
  (_) => DemoAuthRepository(),
);

final firebaseClinicServiceProvider = Provider<FirebaseClinicService>(
  (_) => FirebaseClinicService(),
);

final geminiAiServiceProvider = Provider<GeminiAiService>(
  (ref) => GeminiAiService(storage: ref.watch(secureStorageProvider)),
);

/// Menyimpan akun aktif yang sedang login (default ke akun demo utama bila dibuka langsung).
final currentUserProvider = StateProvider<DemoAccount>(
  (ref) => DemoAuthRepository.defaultDemoAccounts.first,
);

/// Menyimpan riwayat janji temu lokal untuk mode demo/offline (dan cache cepat UI).
final appointmentsProvider = StateProvider<List<ClinicAppointment>>(
  (_) => const [],
);

/// Otomatis memilih Firestore saat login akun Firebase, atau memori lokal saat mode demo/test.
final medicalRecordRepositoryProvider = Provider<MedicalRecordRepository>((
  ref,
) {
  final user = ref.watch(currentUserProvider);
  if (user.isFirebaseAccount && Firebase.apps.isNotEmpty) {
    return FirestoreMedicalRecordRepository(
      uid: user.id,
      clinicService: ref.watch(firebaseClinicServiceProvider),
    );
  }
  return InMemoryMedicalRecordRepository();
});
