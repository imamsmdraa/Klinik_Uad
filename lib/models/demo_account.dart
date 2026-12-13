/// Model akun pasien/pengguna Klinik UAD (mendukung akun demo lokal maupun akun Firebase Cloud).
class DemoAccount {
  const DemoAccount({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.fullName,
    required this.firstName,
    required this.initials,
    required this.roleLabel,
    required this.identityNumber,
    required this.facultyOrUnit,
    required this.programOrTitle,
    required this.bloodType,
    required this.rhesusLabel,
    required this.heightCm,
    required this.weightKg,
    required this.bmiValue,
    required this.bmiCategory,
    required this.bmiBadge,
    required this.allergies,
    required this.chronicConditions,
    required this.lastVaccination,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.insuranceNumber,
    required this.heartRateBpm,
    required this.sleepScore,
    required this.sleepDuration,
    required this.bloodPressure,
    required this.stressLevel,
    required this.queueNumber,
    required this.queuePoli,
    required this.queueDoctor,
    required this.queueTime,
    required this.queueNowServing,
    required this.queueWaitMinutes,
    required this.badgeColorValue,
    this.isFirebaseAccount = false,
    this.isProfileCompleted = true,
  });

  final String id;
  final String username;
  final String email;
  final String password;
  final String fullName;
  final String firstName;
  final String initials;
  final String roleLabel;
  final String identityNumber;
  final String facultyOrUnit;
  final String programOrTitle;
  final String bloodType;
  final String rhesusLabel;
  final int heightCm;
  final int weightKg;
  final double bmiValue;
  final String bmiCategory;
  final String bmiBadge;
  final String allergies;
  final String chronicConditions;
  final String lastVaccination;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String insuranceNumber;
  final int heartRateBpm;
  final String sleepScore;
  final String sleepDuration;
  final String bloodPressure;
  final String stressLevel;
  final String queueNumber;
  final String queuePoli;
  final String queueDoctor;
  final String queueTime;
  final String queueNowServing;
  final String queueWaitMinutes;
  final int badgeColorValue;
  final bool isFirebaseAccount;
  final bool isProfileCompleted;

  bool get hasPhysicalData =>
      heightCm > 0 &&
      weightKg > 0 &&
      bloodType.trim().isNotEmpty &&
      bloodType.trim() != '-';

  DemoAccount copyWith({
    String? id,
    String? username,
    String? email,
    String? password,
    String? fullName,
    String? firstName,
    String? initials,
    String? roleLabel,
    String? identityNumber,
    String? facultyOrUnit,
    String? programOrTitle,
    String? bloodType,
    String? rhesusLabel,
    int? heightCm,
    int? weightKg,
    double? bmiValue,
    String? bmiCategory,
    String? bmiBadge,
    String? allergies,
    String? chronicConditions,
    String? lastVaccination,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? insuranceNumber,
    int? heartRateBpm,
    String? sleepScore,
    String? sleepDuration,
    String? bloodPressure,
    String? stressLevel,
    String? queueNumber,
    String? queuePoli,
    String? queueDoctor,
    String? queueTime,
    String? queueNowServing,
    String? queueWaitMinutes,
    int? badgeColorValue,
    bool? isFirebaseAccount,
    bool? isProfileCompleted,
  }) {
    return DemoAccount(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      firstName: firstName ?? this.firstName,
      initials: initials ?? this.initials,
      roleLabel: roleLabel ?? this.roleLabel,
      identityNumber: identityNumber ?? this.identityNumber,
      facultyOrUnit: facultyOrUnit ?? this.facultyOrUnit,
      programOrTitle: programOrTitle ?? this.programOrTitle,
      bloodType: bloodType ?? this.bloodType,
      rhesusLabel: rhesusLabel ?? this.rhesusLabel,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      bmiValue: bmiValue ?? this.bmiValue,
      bmiCategory: bmiCategory ?? this.bmiCategory,
      bmiBadge: bmiBadge ?? this.bmiBadge,
      allergies: allergies ?? this.allergies,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      lastVaccination: lastVaccination ?? this.lastVaccination,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      insuranceNumber: insuranceNumber ?? this.insuranceNumber,
      heartRateBpm: heartRateBpm ?? this.heartRateBpm,
      sleepScore: sleepScore ?? this.sleepScore,
      sleepDuration: sleepDuration ?? this.sleepDuration,
      bloodPressure: bloodPressure ?? this.bloodPressure,
      stressLevel: stressLevel ?? this.stressLevel,
      queueNumber: queueNumber ?? this.queueNumber,
      queuePoli: queuePoli ?? this.queuePoli,
      queueDoctor: queueDoctor ?? this.queueDoctor,
      queueTime: queueTime ?? this.queueTime,
      queueNowServing: queueNowServing ?? this.queueNowServing,
      queueWaitMinutes: queueWaitMinutes ?? this.queueWaitMinutes,
      badgeColorValue: badgeColorValue ?? this.badgeColorValue,
      isFirebaseAccount: isFirebaseAccount ?? this.isFirebaseAccount,
      isProfileCompleted: isProfileCompleted ?? this.isProfileCompleted,
    );
  }

  /// Konversi profil ke Map untuk disimpan pada Cloud Firestore (tanpa menyimpan kata sandi).
  Map<String, dynamic> toFirestore() {
    return {
      'username': username,
      'email': email,
      'fullName': fullName,
      'firstName': firstName,
      'initials': initials,
      'roleLabel': roleLabel,
      'identityNumber': identityNumber,
      'facultyOrUnit': facultyOrUnit,
      'programOrTitle': programOrTitle,
      'bloodType': bloodType,
      'rhesusLabel': rhesusLabel,
      'heightCm': heightCm,
      'weightKg': weightKg,
      'bmiValue': bmiValue,
      'bmiCategory': bmiCategory,
      'bmiBadge': bmiBadge,
      'allergies': allergies,
      'chronicConditions': chronicConditions,
      'lastVaccination': lastVaccination,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'insuranceNumber': insuranceNumber,
      'heartRateBpm': heartRateBpm,
      'sleepScore': sleepScore,
      'sleepDuration': sleepDuration,
      'bloodPressure': bloodPressure,
      'stressLevel': stressLevel,
      'queueNumber': queueNumber,
      'queuePoli': queuePoli,
      'queueDoctor': queueDoctor,
      'queueTime': queueTime,
      'queueNowServing': queueNowServing,
      'queueWaitMinutes': queueWaitMinutes,
      'badgeColorValue': badgeColorValue,
      'isProfileCompleted': isProfileCompleted,
    };
  }

  factory DemoAccount.newFirebaseProfile({
    required String uid,
    required String fullName,
    required String email,
  }) {
    final cleanedName = fullName.trim().isEmpty
        ? email.split('@').first
        : fullName.trim();
    final cleanedEmail = email.trim().toLowerCase();
    final username = cleanedEmail.split('@').first;
    final parts = cleanedName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final firstName = parts.isEmpty ? 'Pasien' : parts.first;
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : (cleanedName.length >= 2
              ? cleanedName.substring(0, 2).toUpperCase()
              : 'KU');
    final shortId = uid.length >= 6
        ? uid.substring(0, 6).toUpperCase()
        : uid.toUpperCase();

    return DemoAccount(
      id: uid,
      username: username,
      email: cleanedEmail,
      password: '',
      fullName: cleanedName,
      firstName: firstName,
      initials: initials,
      roleLabel: 'Pasien Klinik UAD',
      identityNumber: 'ID: UAD-$shortId',
      facultyOrUnit: 'Sivitas Akademika UAD',
      programOrTitle: 'Akun Terverifikasi Firebase',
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
      queueTime: '10:30 WIB',
      queueNowServing: 'A-08',
      queueWaitMinutes: '~18 menit',
      badgeColorValue: 0xFF1F7A4D,
      isFirebaseAccount: true,
      isProfileCompleted: false,
    );
  }

  factory DemoAccount.fromFirestore(
    String uid,
    Map<String, dynamic> map, {
    String fallbackEmail = '',
    String fallbackName = '',
  }) {
    final defaults = DemoAccount.newFirebaseProfile(
      uid: uid,
      fullName: (map['fullName'] as String?) ?? fallbackName,
      email: (map['email'] as String?) ?? fallbackEmail,
    );

    return defaults.copyWith(
      username: map['username'] as String? ?? defaults.username,
      email: map['email'] as String? ?? defaults.email,
      fullName: map['fullName'] as String? ?? defaults.fullName,
      firstName: map['firstName'] as String? ?? defaults.firstName,
      initials: map['initials'] as String? ?? defaults.initials,
      roleLabel: map['roleLabel'] as String? ?? defaults.roleLabel,
      identityNumber:
          map['identityNumber'] as String? ?? defaults.identityNumber,
      facultyOrUnit: map['facultyOrUnit'] as String? ?? defaults.facultyOrUnit,
      programOrTitle:
          map['programOrTitle'] as String? ?? defaults.programOrTitle,
      bloodType: map['bloodType'] as String? ?? defaults.bloodType,
      rhesusLabel: map['rhesusLabel'] as String? ?? defaults.rhesusLabel,
      heightCm: (map['heightCm'] as num?)?.toInt() ?? defaults.heightCm,
      weightKg: (map['weightKg'] as num?)?.toInt() ?? defaults.weightKg,
      bmiValue: (map['bmiValue'] as num?)?.toDouble() ?? defaults.bmiValue,
      bmiCategory: map['bmiCategory'] as String? ?? defaults.bmiCategory,
      bmiBadge: map['bmiBadge'] as String? ?? defaults.bmiBadge,
      allergies: map['allergies'] as String? ?? defaults.allergies,
      chronicConditions:
          map['chronicConditions'] as String? ?? defaults.chronicConditions,
      lastVaccination:
          map['lastVaccination'] as String? ?? defaults.lastVaccination,
      emergencyContactName:
          map['emergencyContactName'] as String? ??
          defaults.emergencyContactName,
      emergencyContactPhone:
          map['emergencyContactPhone'] as String? ??
          defaults.emergencyContactPhone,
      insuranceNumber:
          map['insuranceNumber'] as String? ?? defaults.insuranceNumber,
      heartRateBpm:
          (map['heartRateBpm'] as num?)?.toInt() ?? defaults.heartRateBpm,
      sleepScore: map['sleepScore'] as String? ?? defaults.sleepScore,
      sleepDuration: map['sleepDuration'] as String? ?? defaults.sleepDuration,
      bloodPressure: map['bloodPressure'] as String? ?? defaults.bloodPressure,
      stressLevel: map['stressLevel'] as String? ?? defaults.stressLevel,
      queueNumber: map['queueNumber'] as String? ?? defaults.queueNumber,
      queuePoli: map['queuePoli'] as String? ?? defaults.queuePoli,
      queueDoctor: map['queueDoctor'] as String? ?? defaults.queueDoctor,
      queueTime: map['queueTime'] as String? ?? defaults.queueTime,
      queueNowServing:
          map['queueNowServing'] as String? ?? defaults.queueNowServing,
      queueWaitMinutes:
          map['queueWaitMinutes'] as String? ?? defaults.queueWaitMinutes,
      badgeColorValue:
          (map['badgeColorValue'] as num?)?.toInt() ?? defaults.badgeColorValue,
      isFirebaseAccount: true,
      isProfileCompleted: map['isProfileCompleted'] as bool? ??
          ((map['heightCm'] as num?)?.toInt() ?? 0) > 0,
    );
  }
}
