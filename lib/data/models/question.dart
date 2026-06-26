import 'package:cloud_firestore/cloud_firestore.dart';

enum QuestionStatus { pending, answered, rejected }

QuestionStatus parseQuestionStatus(String? raw) {
  switch (raw) {
    case 'answered':
      return QuestionStatus.answered;
    case 'rejected':
      return QuestionStatus.rejected;
    default:
      return QuestionStatus.pending;
  }
}

class EntityQuestion {
  final String id;
  final String targetType;
  final String targetId;
  final String uid;
  final String userName;
  final String question;
  final String? answer;
  final String? answeredBy;
  final QuestionStatus status;
  final DateTime createdAt;

  const EntityQuestion({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.uid,
    required this.userName,
    required this.question,
    this.answer,
    this.answeredBy,
    required this.status,
    required this.createdAt,
  });

  factory EntityQuestion.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    final ts = d['createdAt'];
    return EntityQuestion(
      id: doc.id,
      targetType: d['targetType'] as String? ?? 'college',
      targetId: d['targetId'] as String? ?? '',
      uid: d['uid'] as String? ?? '',
      userName: d['userName'] as String? ?? '',
      question: d['question'] as String? ?? '',
      answer: d['answer'] as String?,
      answeredBy: d['answeredBy'] as String?,
      status: parseQuestionStatus(d['status'] as String?),
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'targetType': targetType,
        'targetId': targetId,
        'uid': uid,
        'userName': userName,
        'question': question,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      };
}
