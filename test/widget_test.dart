import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:klinik_uad/main.dart';
import 'package:klinik_uad/models/demo_account.dart';
import 'package:klinik_uad/models/medical_record.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> openHome(WidgetTester tester) async {
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'ahmad');
    await tester.enterText(find.byType(TextFormField).at(1), '1234');
    await tester.ensureVisible(find.text('Masuk').last);
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan intro dan halaman masuk Klinik UAD', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    expect(find.textContaining('Aplikasi'), findsOneWidget);
    expect(find.textContaining('kesehatan Anda'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Masuk ke akun Klinik UAD Anda'), findsOneWidget);
  });

  testWidgets('menampilkan dan memvalidasi pendaftaran Klinik UAD', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    await tester.tap(find.text('Buat Akun'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Akun'), findsOneWidget);
    expect(find.text('Buat akun Klinik UAD baru Anda'), findsOneWidget);
    expect(find.text('Konfirmasi Kata Sandi'), findsOneWidget);
    expect(find.text('Atau lanjutkan dengan'), findsOneWidget);

    await tester.ensureVisible(find.text('Daftar').last);
    await tester.tap(find.text('Daftar').last);
    await tester.pumpAndSettle();
    expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
  });

  testWidgets('menampilkan beranda Klinik UAD berbahasa Indonesia', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await openHome(tester);

    expect(find.text('KLINIK UAD'), findsOneWidget);
    expect(find.text('Halo, Ahmad'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.text('Tips & Artikel'), findsOneWidget);
  });

  testWidgets('navigasi bawah berpindah ke janji temu', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await openHome(tester);

    await tester.tap(find.text('Janji Temu').first);
    await tester.pumpAndSettle();

    expect(find.text('Pendaftaran Dokter'), findsOneWidget);
  });

  testWidgets('navigasi ke rekam medis menampilkan proteksi PIN', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await openHome(tester);

    await tester.tap(find.text('Rekam Medis').last);
    await tester.pumpAndSettle();

    expect(find.text('Keamanan Rekam Medis'), findsOneWidget);
    expect(find.text('Buat PIN Rekam Medis'), findsOneWidget);
  });

  testWidgets('navigasi ke pengingat obat menampilkan kepatuhan obat', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await openHome(tester);

    await tester.tap(find.text('Pengingat').first);
    await tester.pumpAndSettle();

    expect(find.text('Pengingat Minum Obat'), findsOneWidget);
    expect(find.text('Kepatuhan Hari Ini'), findsOneWidget);
    expect(find.text('Amoxicillin 500 mg'), findsOneWidget);
  });

  testWidgets('navigasi ke profil menampilkan parameter medis', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await openHome(tester);

    await tester.tap(find.text('Profil').first);
    await tester.pumpAndSettle();

    expect(find.text('Profil & Kesehatan'), findsOneWidget);
    expect(find.text('Parameter Fisik & Medis'), findsOneWidget);
    expect(
      find.text('Buka Kartu Pasien Digital (Kode QR)'),
      findsOneWidget,
    );
  });

  testWidgets('menggunakan font Poppins dan mendukung akun demo lain', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.textTheme.bodyMedium?.fontFamily, 'Poppins');

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Kredensial salah ditolak dengan pesan error
    await tester.enterText(find.byType(TextFormField).at(0), 'ahmad');
    await tester.enterText(find.byType(TextFormField).at(1), 'salah');
    await tester.ensureVisible(find.text('Masuk').last);
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Nama pengguna/email atau kata sandi salah'),
      findsOneWidget,
    );

    // Masuk menggunakan akun demo Siti Rahmawati
    await tester.enterText(find.byType(TextFormField).at(0), 'siti');
    await tester.enterText(find.byType(TextFormField).at(1), 'siti123');
    await tester.ensureVisible(find.text('Masuk').last);
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();

    expect(find.text('Halo, Siti'), findsOneWidget);
    expect(find.text('B-05'), findsOneWidget);
  });

  test('serialisasi profil Firestore dan MedicalRecord berjalan konsisten', () {
    final profile = DemoAccount.newFirebaseProfile(
      uid: 'uid-test-99',
      fullName: 'Rina Kusuma',
      email: 'rina@webmail.uad.ac.id',
    );
    final map = profile.toFirestore();
    expect(map.containsKey('password'), isFalse);

    final restored = DemoAccount.fromFirestore('uid-test-99', map);
    expect(restored.id, 'uid-test-99');
    expect(restored.fullName, 'Rina Kusuma');
    expect(restored.firstName, 'Rina');
    expect(restored.initials, 'RK');
    expect(restored.isFirebaseAccount, isTrue);

    final rec = MedicalRecord(
      id: 'REC-2026-999',
      date: '13 Des 2026',
      clinic: 'Poli Umum',
      doctor: 'dr. Alya Rahman',
      diagnosis: 'Kontrol Sehat',
      symptoms: 'Tidak ada keluhan',
      vitalSigns: 'TD: 120/80 mmHg',
      prescriptions: const ['Vitamin C 500 mg'],
      labResults: 'Normal',
      status: 'Selesai',
    );
    final recRestored = MedicalRecord.fromMap(rec.toMap());
    expect(recRestored.id, 'REC-2026-999');
    expect(recRestored.diagnosis, 'Kontrol Sehat');
    expect(recRestored.prescriptions, ['Vitamin C 500 mg']);
  });
}
