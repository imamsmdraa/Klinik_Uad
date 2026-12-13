import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/medical_record.dart';
import '../services/firebase_clinic_service.dart';
import 'medical_record_repository.dart';

/// Implementasi `MedicalRecordRepository` berbasis Cloud Firestore
/// pada subkoleksi `users/{uid}/medical_records`.
class FirestoreMedicalRecordRepository implements MedicalRecordRepository {
  FirestoreMedicalRecordRepository({
    required this.uid,
    FirebaseFirestore? firestore,
    FirebaseClinicService? clinicService,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _clinicService = clinicService ?? FirebaseClinicService();

  final String uid;
  final FirebaseFirestore _firestore;
  final FirebaseClinicService _clinicService;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users').doc(uid).collection('medical_records');

  @override
  Future<List<MedicalRecord>> getAll() async {
    await _clinicService.seedInitialMedicalRecordsIfEmpty(uid);
    final snapshot = await _collection.get();
    final records = snapshot.docs
        .map((doc) => MedicalRecord.fromMap(doc.data(), docId: doc.id))
        .toList();
    records.sort((a, b) => b.id.compareTo(a.id));
    return List.unmodifiable(records);
  }

  @override
  Future<void> add(MedicalRecord record) async {
    final docRef = _collection.doc(record.id);
    final existing = await docRef.get();
    if (existing.exists) throw StateError('ID rekam medis sudah ada.');
    await docRef.set({
      ...record.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> update(MedicalRecord record) async {
    final docRef = _collection.doc(record.id);
    final existing = await docRef.get();
    if (!existing.exists) throw StateError('ID rekam medis tidak ditemukan.');
    await docRef.set({
      ...record.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> remove(String id) async {
    if (id.trim().isEmpty) throw ArgumentError('ID wajib diisi.');
    await _collection.doc(id).delete();
  }

  @override
  Future<void> clear() async {
    final snapshot = await _collection.get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
