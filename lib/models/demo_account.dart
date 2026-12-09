/// Model akun demo lokal untuk simulasi autentikasi dan profil pasien Klinik UAD.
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
}
