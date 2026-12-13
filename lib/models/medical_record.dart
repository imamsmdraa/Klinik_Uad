class MedicalRecord {
  MedicalRecord({
    required this.id,
    required this.date,
    required this.clinic,
    required this.doctor,
    required this.diagnosis,
    required this.symptoms,
    required this.vitalSigns,
    required List<String> prescriptions,
    required this.labResults,
    required this.status,
  }) : prescriptions = List.unmodifiable(prescriptions) {
    if (id.trim().isEmpty) throw ArgumentError('ID rekam medis wajib diisi.');
  }

  final String id;
  final String date;
  final String clinic;
  final String doctor;
  final String diagnosis;
  final String symptoms;
  final String vitalSigns;
  final List<String> prescriptions;
  final String labResults;
  final String status;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'clinic': clinic,
      'doctor': doctor,
      'diagnosis': diagnosis,
      'symptoms': symptoms,
      'vitalSigns': vitalSigns,
      'prescriptions': prescriptions,
      'labResults': labResults,
      'status': status,
    };
  }

  factory MedicalRecord.fromMap(Map<String, dynamic> map, {String? docId}) {
    final rawPrescriptions = map['prescriptions'];
    final prescriptions = rawPrescriptions is Iterable
        ? rawPrescriptions.map((e) => e.toString()).toList()
        : <String>[];

    return MedicalRecord(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? map['id'] as String
          : (docId ?? 'REC-UNKNOWN'),
      date: map['date'] as String? ?? '-',
      clinic: map['clinic'] as String? ?? 'Poli Umum',
      doctor: map['doctor'] as String? ?? '-',
      diagnosis: map['diagnosis'] as String? ?? '-',
      symptoms: map['symptoms'] as String? ?? '-',
      vitalSigns: map['vitalSigns'] as String? ?? '-',
      prescriptions: prescriptions,
      labResults: map['labResults'] as String? ?? '-',
      status: map['status'] as String? ?? 'Selesai',
    );
  }
}
