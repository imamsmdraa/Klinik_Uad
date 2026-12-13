import '../models/demo_account.dart';

/// Repositori akun demo offline untuk pengujian dan demonstrasi aplikasi Klinik UAD.
/// Daftar akun ini juga didokumentasikan secara lengkap pada file `akun_demo.md`.
class DemoAuthRepository {
  DemoAuthRepository() : _accounts = List<DemoAccount>.from(defaultDemoAccounts);

  static const List<DemoAccount> defaultDemoAccounts = [
    DemoAccount(
      id: 'demo-mhs-1',
      username: 'ahmad',
      email: 'ahmad.hidayat@webmail.uad.ac.id',
      password: '1234',
      fullName: 'Ahmad Nur Hidayat',
      firstName: 'Ahmad',
      initials: 'AN',
      roleLabel: 'Mahasiswa Aktif',
      identityNumber: 'NIM: 2100018099',
      facultyOrUnit: 'Fakultas Teknologi Industri',
      programOrTitle: 'Informatika · S1 Reguler',
      bloodType: 'O+',
      rhesusLabel: 'Rhesus Positif',
      heightCm: 175,
      weightKg: 68,
      bmiValue: 22.2,
      bmiCategory: 'Kategori: Berat Badan Ideal & Sehat',
      bmiBadge: 'Normal',
      allergies: 'Penisilin, Makanan Laut',
      chronicConditions: 'Tidak ada catatan penyakit kronis aktif',
      lastVaccination: 'COVID-19 Dosis Penguat 2, Influenza (Okt 2025)',
      emergencyContactName: 'Ibu Hj. Maryam (Ibu Kandung)',
      emergencyContactPhone: '0812-3456-7890',
      insuranceNumber: 'BPJS Kesehatan No. 000182763541',
      heartRateBpm: 72,
      sleepScore: '92%',
      sleepDuration: '7j 45m',
      bloodPressure: '118/76',
      stressLevel: 'Rendah',
      queueNumber: 'A-12',
      queuePoli: 'Poli Umum',
      queueDoctor: 'dr. Alya Rahman',
      queueTime: '10:30 WIB',
      queueNowServing: 'A-08',
      queueWaitMinutes: '~18 menit',
      badgeColorValue: 0xFF1F7A4D,
    ),
    DemoAccount(
      id: 'demo-mhs-2',
      username: 'siti',
      email: 'siti.rahmawati@webmail.uad.ac.id',
      password: 'siti123',
      fullName: 'Siti Rahmawati',
      firstName: 'Siti',
      initials: 'SR',
      roleLabel: 'Mahasiswa Aktif',
      identityNumber: 'NIM: 2200023104',
      facultyOrUnit: 'Fakultas Farmasi',
      programOrTitle: 'Farmasi · S1 Reguler',
      bloodType: 'A+',
      rhesusLabel: 'Rhesus Positif',
      heightCm: 162,
      weightKg: 54,
      bmiValue: 20.6,
      bmiCategory: 'Kategori: Berat Badan Ideal & Sehat',
      bmiBadge: 'Normal',
      allergies: 'Debu rumah (Rhinitis Alergi)',
      chronicConditions: 'Asma ringan terkontrol',
      lastVaccination: 'Influenza Tahunan (Sep 2026)',
      emergencyContactName: 'Bapak H. Sutrisno (Ayah)',
      emergencyContactPhone: '0813-2890-4411',
      insuranceNumber: 'BPJS Kesehatan No. 000249817263',
      heartRateBpm: 68,
      sleepScore: '88%',
      sleepDuration: '7j 15m',
      bloodPressure: '112/74',
      stressLevel: 'Rendah',
      queueNumber: 'B-05',
      queuePoli: 'Poli Gigi',
      queueDoctor: 'drg. Dimas Prasetyo, Sp.KG',
      queueTime: '13:30 WIB',
      queueNowServing: 'B-03',
      queueWaitMinutes: '~12 menit',
      badgeColorValue: 0xFF0F766E,
    ),
    DemoAccount(
      id: 'demo-dosen-1',
      username: 'budi.dosen',
      email: 'budi.santoso@tif.uad.ac.id',
      password: 'dosen123',
      fullName: 'Dr. Budi Santoso, M.Kom.',
      firstName: 'Budi',
      initials: 'BS',
      roleLabel: 'Dosen Tetap',
      identityNumber: 'NIY: 60120714',
      facultyOrUnit: 'Fakultas Teknologi Industri',
      programOrTitle: 'Dosen Teknik Informatika',
      bloodType: 'B+',
      rhesusLabel: 'Rhesus Positif',
      heightCm: 172,
      weightKg: 74,
      bmiValue: 25.0,
      bmiCategory: 'Kategori: Ideal (Pemantauan Rutin)',
      bmiBadge: 'Ideal',
      allergies: 'Tidak ada alergi obat diketahui',
      chronicConditions: 'Hipertensi derajat 1 (rutin kontrol)',
      lastVaccination: 'COVID-19 Dosis Penguat 2, Hepatitis B (2025)',
      emergencyContactName: 'Ibu Ratna Dewi (Istri)',
      emergencyContactPhone: '0811-2654-9902',
      insuranceNumber: 'BPJS Kesehatan No. 000109283746',
      heartRateBpm: 76,
      sleepScore: '84%',
      sleepDuration: '6j 50m',
      bloodPressure: '126/82',
      stressLevel: 'Sedang',
      queueNumber: 'C-04',
      queuePoli: 'Penyakit Dalam',
      queueDoctor: 'dr. Hendra Wicaksono, Sp.PD',
      queueTime: '09:00 WIB',
      queueNowServing: 'C-02',
      queueWaitMinutes: '~15 menit',
      badgeColorValue: 0xFF0369A1,
    ),
    DemoAccount(
      id: 'demo-staf-1',
      username: 'dewi.staf',
      email: 'dewi.lestari@uad.ac.id',
      password: 'staf123',
      fullName: 'Dewi Lestari',
      firstName: 'Dewi',
      initials: 'DL',
      roleLabel: 'Tendik / Staf UAD',
      identityNumber: 'NIPM: 19890412201501',
      facultyOrUnit: 'Biro Akademik & Admisi (BAA)',
      programOrTitle: 'Staf Administrasi Kampus 4',
      bloodType: 'AB+',
      rhesusLabel: 'Rhesus Positif',
      heightCm: 159,
      weightKg: 56,
      bmiValue: 22.2,
      bmiCategory: 'Kategori: Berat Badan Ideal & Sehat',
      bmiBadge: 'Normal',
      allergies: 'Aspirin / NSAID tertentu',
      chronicConditions: 'Dispepsia episodik (maag ringan)',
      lastVaccination: 'Influenza Tahunan (Agu 2026)',
      emergencyContactName: 'Bapak Arif Wibowo (Suami)',
      emergencyContactPhone: '0857-4321-8812',
      insuranceNumber: 'BPJS Kesehatan No. 000317654298',
      heartRateBpm: 70,
      sleepScore: '90%',
      sleepDuration: '7j 30m',
      bloodPressure: '116/76',
      stressLevel: 'Rendah',
      queueNumber: 'A-15',
      queuePoli: 'Poli Umum',
      queueDoctor: 'dr. Alya Rahman',
      queueTime: '14:00 WIB',
      queueNowServing: 'A-12',
      queueWaitMinutes: '~14 menit',
      badgeColorValue: 0xFF7C3AED,
    ),
    DemoAccount(
      id: 'demo-dokter-1',
      username: 'dokter.alya',
      email: 'alya.rahman@klinik.uad.ac.id',
      password: 'klinik123',
      fullName: 'dr. Alya Rahman',
      firstName: 'dr. Alya',
      initials: 'AR',
      roleLabel: 'Dokter Klinik UAD',
      identityNumber: 'STR: 3421100124198765',
      facultyOrUnit: 'Klinik Pratama UAD Kampus 4',
      programOrTitle: 'Dokter Umum · Ruang 102',
      bloodType: 'O-',
      rhesusLabel: 'Rhesus Negatif',
      heightCm: 165,
      weightKg: 58,
      bmiValue: 21.3,
      bmiCategory: 'Kategori: Berat Badan Ideal & Sehat',
      bmiBadge: 'Normal',
      allergies: 'Tidak ada alergi tercatat',
      chronicConditions: 'Sehat — Pemeriksaan berkala staf medis',
      lastVaccination: 'Hepatitis B Penguat, Influenza (2026)',
      emergencyContactName: 'Unit Gawat Darurat Klinik UAD',
      emergencyContactPhone: '(0274) 563515',
      insuranceNumber: 'BPJS Kesehatan No. 000199482716',
      heartRateBpm: 66,
      sleepScore: '94%',
      sleepDuration: '8j 00m',
      bloodPressure: '114/72',
      stressLevel: 'Rendah',
      queueNumber: 'A-08',
      queuePoli: 'Poli Umum (Bertugas)',
      queueDoctor: 'Ruang 102 · Kampus 4',
      queueTime: '08:00 - 15:00 WIB',
      queueNowServing: 'A-08',
      queueWaitMinutes: 'Sedang Praktik',
      badgeColorValue: 0xFFD97706,
    ),
  ];

  final List<DemoAccount> _accounts;

  List<DemoAccount> get accounts => List.unmodifiable(_accounts);

  DemoAccount? authenticate(String identifier, String password) {
    final normalized = identifier.trim().toLowerCase();
    for (final account in _accounts) {
      final matchesIdentity =
          account.username.toLowerCase() == normalized ||
          account.email.toLowerCase() == normalized;
      if (matchesIdentity && account.password == password) {
        return account;
      }
    }
    return null;
  }

  DemoAccount register({
    required String fullName,
    required String email,
    required String password,
  }) {
    final cleanedName = fullName.trim();
    final cleanedEmail = email.trim().toLowerCase();
    final username = cleanedEmail.split('@').first;
    final parts = cleanedName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final firstName = parts.isEmpty ? 'Pasien' : parts.first;
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : (cleanedName.length >= 2
              ? cleanedName.substring(0, 2).toUpperCase()
              : 'KU');

    final existingIndex = _accounts.indexWhere(
      (a) =>
          a.email.toLowerCase() == cleanedEmail ||
          a.username.toLowerCase() == username,
    );

    final newAccount = DemoAccount(
      id: 'reg-${DateTime.now().millisecondsSinceEpoch}',
      username: username,
      email: cleanedEmail,
      password: password,
      fullName: cleanedName,
      firstName: firstName,
      initials: initials,
      roleLabel: 'Pasien Baru UAD',
      identityNumber: 'ID: UAD-${1000 + _accounts.length}',
      facultyOrUnit: 'Sivitas Akademika UAD',
      programOrTitle: 'Akun Terdaftar Lokal',
      bloodType: '-',
      rhesusLabel: 'Belum diisi',
      heightCm: 0,
      weightKg: 0,
      bmiValue: 0.0,
      bmiCategory: 'Lengkapi tinggi & berat badan untuk menghitung IMT',
      bmiBadge: 'Belum diisi',
      allergies: 'Belum ada catatan alergi',
      chronicConditions: 'Tidak ada catatan penyakit kronis aktif',
      lastVaccination: 'Belum tercatat',
      emergencyContactName: 'Belum diatur',
      emergencyContactPhone: '-',
      insuranceNumber: 'Belum tertaut (dapat diisi di Profil)',
      heartRateBpm: 72,
      sleepScore: '90%',
      sleepDuration: '7j 30m',
      bloodPressure: '118/78',
      stressLevel: 'Rendah',
      queueNumber: 'A-14',
      queuePoli: 'Poli Umum',
      queueDoctor: 'dr. Alya Rahman',
      queueTime: '11:00 WIB',
      queueNowServing: 'A-08',
      queueWaitMinutes: '~20 menit',
      badgeColorValue: 0xFF1F7A4D,
      isProfileCompleted: false,
    );

    if (existingIndex >= 0) {
      _accounts[existingIndex] = newAccount;
    } else {
      _accounts.add(newAccount);
    }
    return newAccount;
  }

  void updateAccount(DemoAccount updated) {
    final idx = _accounts.indexWhere((a) => a.id == updated.id);
    if (idx >= 0) {
      _accounts[idx] = updated;
    }
  }
}
