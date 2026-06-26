import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuditLogRepository {
  AuditLogRepository._();
  static final instance = AuditLogRepository._();

  final _db = FirebaseFirestore.instance;

  Future<void> log({
    required String action,
    required String targetType,
    required String targetId,
    String? detail,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'system';
    await _db.collection('audit_logs').add({
      'action': action,
      'targetType': targetType,
      'targetId': targetId,
      if (detail != null) 'detail': detail,
      'actorUid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
