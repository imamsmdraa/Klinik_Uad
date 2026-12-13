import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/clinic_appointment.dart';
import '../models/demo_account.dart';
import '../repositories/in_memory_medical_record_repository.dart';

/// Hasil operasi autentikasi Firebase.
class FirebaseAuthResult {
  const FirebaseAuthResult.success(this.account) : errorMessage = null;
  const FirebaseAuthResult.failure(this.errorMessage) : account = null;

  final DemoAccount? account;
  final String? errorMessage;

  bool get isSuccess => account != null;
}

/// Layanan terpusat untuk Firebase Auth dan Cloud Firestore (profil, janji temu, antrean).
/// Aman dipanggil di lingkungan pengujian/offline: selalu mengecek `Firebase.apps.isNotEmpty`.
class FirebaseClinicService {
  bool get isAvailable => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _appointmentsCol(String uid) =>
      _userDoc(uid).collection('appointments');

  CollectionReference<Map<String, dynamic>> _medicalRecordsCol(String uid) =>
      _userDoc(uid).collection('medical_records');

  /// Memulihkan sesi Firebase Auth yang masih aktif saat aplikasi dibuka kembali.
  Future<DemoAccount?> restoreActiveSession() async {
    if (!isAvailable) return null;
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      return await _loadOrCreateProfile(
        uid: user.uid,
        email: user.email ?? '',
        fullName: user.displayName ?? '',
      );
    } catch (e) {
      debugPrint('Gagal memuat profil Firestore saat pulihkan sesi: $e');
      return DemoAccount.newFirebaseProfile(
        uid: user.uid,
        fullName: user.displayName ?? '',
        email: user.email ?? '',
      );
    }
  }

  /// Masuk dengan akun Firebase Auth nyata (email & kata sandi) lalu memuat profil dari Firestore.
  Future<FirebaseAuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isAvailable) {
      return const FirebaseAuthResult.failure(
        'Firebase belum aktif di perangkat ini.',
      );
    }

    User? user;
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      user = credential.user;
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'FirebaseAuthException saat login: code=${e.code}, message=${e.message}',
      );
      return FirebaseAuthResult.failure(_mapAuthError(e));
    } catch (e) {
      debugPrint('Error tak terduga saat login Firebase: $e');
      return FirebaseAuthResult.failure(
        'Terjadi kesalahan saat menghubungi Firebase Auth ($e). Periksa koneksi internet Anda.',
      );
    }

    if (user == null) {
      return const FirebaseAuthResult.failure(
        'Gagal memuat data pengguna dari Firebase.',
      );
    }

    try {
      final profile = await _loadOrCreateProfile(
        uid: user.uid,
        email: user.email ?? email.trim(),
        fullName: user.displayName ?? '',
      );
      return FirebaseAuthResult.success(profile);
    } catch (e) {
      debugPrint('Login Firebase berhasil, tetapi sinkronisasi Firestore gagal: $e');
      return FirebaseAuthResult.success(
        DemoAccount.newFirebaseProfile(
          uid: user.uid,
          fullName: user.displayName ?? '',
          email: user.email ?? email.trim(),
        ),
      );
    }
  }

  /// Mendaftar akun baru di Firebase Auth sekaligus membuat dokumen profil & contoh rekam medis di Firestore.
  Future<FirebaseAuthResult> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (!isAvailable) {
      return const FirebaseAuthResult.failure(
        'Firebase belum aktif di perangkat ini.',
      );
    }

    User? user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      user = credential.user;
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'FirebaseAuthException saat daftar: code=${e.code}, message=${e.message}',
      );
      return FirebaseAuthResult.failure(_mapAuthError(e));
    } catch (e) {
      debugPrint('Error tak terduga saat daftar Firebase: $e');
      return FirebaseAuthResult.failure(
        'Gagal mendaftar ke Firebase Auth ($e). Periksa koneksi internet Anda.',
      );
    }

    if (user == null) {
      return const FirebaseAuthResult.failure(
        'Akun gagal dibuat di Firebase.',
      );
    }

    try {
      await user.updateDisplayName(fullName.trim());
    } catch (e) {
      debugPrint('Peringatan updateDisplayName gagal: $e');
    }

    final profile = DemoAccount.newFirebaseProfile(
      uid: user.uid,
      fullName: fullName.trim(),
      email: email.trim(),
    );

    try {
      await _userDoc(user.uid).set({
        ...profile.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Isi contoh rekam medis awal di subkoleksi pengguna agar fitur EMR langsung siap diuji.
      await seedInitialMedicalRecordsIfEmpty(user.uid);
    } catch (e) {
      debugPrint(
        'Akun Firebase Auth dibuat, tetapi gagal menulis profil awal ke Firestore: $e',
      );
    }

    return FirebaseAuthResult.success(profile);
  }

  /// Mengirim tautan pengaturan ulang kata sandi melalui Firebase Auth.
  Future<String?> sendPasswordReset(String email) async {
    if (!isAvailable) {
      return 'Firebase belum aktif di perangkat ini.';
    }
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'FirebaseAuthException saat reset password: code=${e.code}, message=${e.message}',
      );
      return _mapAuthError(e);
    } catch (_) {
      return 'Gagal mengirim email pemulihan kata sandi.';
    }
  }

  /// Keluar dari sesi Firebase Auth.
  Future<void> signOut() async {
    if (!isAvailable) return;
    if (_auth.currentUser != null) {
      await _auth.signOut();
    }
  }

  /// Menyimpan pembaruan profil kesehatan pasien ke Cloud Firestore.
  Future<DemoAccount> saveProfile(DemoAccount account) async {
    if (isAvailable && account.isFirebaseAccount) {
      await _userDoc(account.id).set({
        ...account.toFirestore(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    return account;
  }

  /// Menyimpan pendaftaran janji temu ke Cloud Firestore & memperbarui antrean aktif pasien.
  Future<DemoAccount> createAppointment({
    required DemoAccount user,
    required ClinicAppointment appointment,
    required String timeLabel,
  }) async {
    final updatedUser = user.copyWith(
      queueNumber: appointment.queueNumber,
      queuePoli: appointment.clinicType,
      queueDoctor: appointment.doctorName,
      queueTime: timeLabel,
      queueNowServing: _estimateNowServing(appointment.queueNumber),
      queueWaitMinutes: '~15 menit',
    );

    if (isAvailable && user.isFirebaseAccount) {
      final batch = _db.batch();
      batch.set(_appointmentsCol(user.id).doc(appointment.id), {
        ...appointment.toJson(),
        'timeLabel': timeLabel,
        'serverCreatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(_userDoc(user.id), {
        'queueNumber': updatedUser.queueNumber,
        'queuePoli': updatedUser.queuePoli,
        'queueDoctor': updatedUser.queueDoctor,
        'queueTime': updatedUser.queueTime,
        'queueNowServing': updatedUser.queueNowServing,
        'queueWaitMinutes': updatedUser.queueWaitMinutes,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await batch.commit();
    }

    return updatedUser;
  }

  /// Mengambil riwayat janji temu milik pengguna dari Cloud Firestore.
  Future<List<ClinicAppointment>> getAppointments(DemoAccount user) async {
    if (!isAvailable || !user.isFirebaseAccount) return const [];
    final snapshot = await _appointmentsCol(
      user.id,
    ).orderBy('createdAt', descending: true).get();

    return snapshot.docs
        .map((doc) => ClinicAppointment.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  /// Membatalkan antrean / janji temu di Firestore.
  Future<void> cancelAppointment({
    required DemoAccount user,
    required String appointmentId,
  }) async {
    if (!isAvailable || !user.isFirebaseAccount) return;
    await _appointmentsCol(user.id).doc(appointmentId).set({
      'status': 'dibatalkan',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Menambahkan contoh rekam medis awal bila subkoleksi `medical_records` pengguna masih kosong.
  Future<void> seedInitialMedicalRecordsIfEmpty(String uid) async {
    if (!isAvailable) return;
    final col = _medicalRecordsCol(uid);
    final existing = await col.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final seedRepo = InMemoryMedicalRecordRepository();
    final defaults = await seedRepo.getAll();
    final batch = _db.batch();
    for (final record in defaults) {
      batch.set(col.doc(record.id), {
        ...record.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<DemoAccount> _loadOrCreateProfile({
    required String uid,
    required String email,
    required String fullName,
  }) async {
    final doc = await _userDoc(uid).get();
    if (doc.exists && doc.data() != null) {
      return DemoAccount.fromFirestore(
        uid,
        doc.data()!,
        fallbackEmail: email,
        fallbackName: fullName,
      );
    }

    final created = DemoAccount.newFirebaseProfile(
      uid: uid,
      fullName: fullName,
      email: email,
    );
    await _userDoc(uid).set({
      ...created.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await seedInitialMedicalRecordsIfEmpty(uid);
    return created;
  }

  String _estimateNowServing(String queueNumber) {
    final parts = queueNumber.split('-');
    if (parts.length != 2) return 'A-08';
    final numVal = int.tryParse(parts[1]) ?? 10;
    final serving = (numVal - 3).clamp(1, 99);
    return '${parts[0]}-${serving.toString().padLeft(2, '0')}';
  }

  String _mapAuthError(FirebaseAuthException e) {
    final normalizedCode = e.code
        .trim()
        .toLowerCase()
        .replaceFirst('auth/', '')
        .replaceAll('_', '-');

    switch (normalizedCode) {
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan. Hubungi admin Klinik UAD.';
      case 'user-not-found':
        return 'Akun dengan email tersebut belum terdaftar di Firebase. Silakan klik "Daftar" terlebih dahulu.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Email atau kata sandi tidak sesuai, atau akun belum terdaftar di Firebase. Silakan cek kembali atau daftar ulang.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar di Firebase. Silakan langsung masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Silakan tunggu beberapa saat.';
      case 'network-request-failed':
        return 'Koneksi internet tidak tersedia. Coba lagi saat terhubung.';
      case 'operation-not-allowed':
      case 'configuration-not-found':
      case 'admin-restricted-operation':
        return 'Metode masuk Email/Kata Sandi belum diaktifkan di Firebase Console (Authentication → Sign-in method).';
      case 'invalid-api-key':
      case 'app-not-authorized':
        return 'Konfigurasi API Key / domain Firebase belum sesuai di Firebase Console.';
      case 'internal-error':
        return 'Terjadi kendala pada Firebase Auth. Pastikan metode Email/Kata Sandi sudah diaktifkan di Firebase Console.';
      default:
        final msg = e.message?.trim() ?? '';
        final isGenericMsg =
            msg.isEmpty || msg.toLowerCase() == 'error' || msg == 'null';
        if (isGenericMsg) {
          return 'Gagal masuk ke Firebase (kode: ${e.code}). Pastikan akun sudah terdaftar di Firebase Auth & metode Email/Password aktif di Firebase Console.';
        }
        return '$msg (kode: ${e.code})';
    }
  }
}
