import 'package:cloud_firestore/cloud_firestore.dart';

import 'audit_log_repository.dart';
import 'models/question.dart';
import 'notification_repository.dart';

class QuestionRepository {
  QuestionRepository._();
  static final instance = QuestionRepository._();

  final _db = FirebaseFirestore.instance;

  Stream<List<EntityQuestion>> watchAnsweredQuestions(
    String targetType,
    String targetId,
  ) {
    return _db
        .collection('questions')
        .where('targetType', isEqualTo: targetType)
        .where('targetId', isEqualTo: targetId)
        .snapshots()
        .map((s) {
      final list = s.docs
          .map((d) => EntityQuestion.fromFirestore(d))
          .where((q) => q.status == QuestionStatus.answered)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<EntityQuestion>> watchPendingQuestions() {
    return _db
        .collection('questions')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => EntityQuestion.fromFirestore(d)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> submitQuestion(EntityQuestion question) {
    return _db.collection('questions').add(question.toMap());
  }

  Future<void> answerQuestion(
    String questionId, {
    required String answer,
    required String answeredBy,
    required String askerUid,
    required String targetLabel,
  }) async {
    await _db.collection('questions').doc(questionId).update({
      'answer': answer.trim(),
      'answeredBy': answeredBy,
      'status': 'answered',
    });
    await AuditLogRepository.instance.log(
      action: 'question_answered',
      targetType: 'question',
      targetId: questionId,
      detail: targetLabel,
    );
    await NotificationRepository.instance.createForUser(
      askerUid,
      title: 'Your question was answered',
      body: 'An admin replied about $targetLabel.',
      type: 'qa_answered',
    );
  }

  Future<void> rejectQuestion(String questionId, {String? reason}) async {
    await _db.collection('questions').doc(questionId).update({
      'status': 'rejected',
      if (reason != null && reason.isNotEmpty) 'rejectReason': reason,
    });
  }
}
