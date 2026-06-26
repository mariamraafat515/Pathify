import 'package:cloud_firestore/cloud_firestore.dart';

enum ReviewTargetType { college, university, institution }

extension ReviewTargetTypeX on ReviewTargetType {
  String get value {
    switch (this) {
      case ReviewTargetType.college:
        return 'college';
      case ReviewTargetType.university:
        return 'university';
      case ReviewTargetType.institution:
        return 'institution';
    }
  }
}

ReviewTargetType? parseTargetType(String? raw) {
  switch (raw) {
    case 'college':
      return ReviewTargetType.college;
    case 'university':
      return ReviewTargetType.university;
    case 'institution':
      return ReviewTargetType.institution;
    default:
      return null;
  }
}

enum ReviewStatus { pending, approved, rejected }

ReviewStatus _parseStatus(String? raw) {
  switch (raw) {
    case 'approved':
      return ReviewStatus.approved;
    case 'rejected':
      return ReviewStatus.rejected;
    default:
      return ReviewStatus.pending;
  }
}

class Review {
  final String id;
  final ReviewTargetType targetType;
  final String targetId;
  final String uid;
  final String userName;
  final int stars;
  final String text;
  final ReviewStatus status;
  final DateTime createdAt;
  final String? rejectReason;

  const Review({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.uid,
    required this.userName,
    required this.stars,
    required this.text,
    required this.status,
    required this.createdAt,
    this.rejectReason,
  });

  factory Review.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    final ts = d['createdAt'];
    final dt = ts is Timestamp ? ts.toDate() : DateTime.now();
    return Review(
      id: doc.id,
      targetType: parseTargetType(d['targetType'] as String?) ??
          ReviewTargetType.college,
      targetId: d['targetId'] as String? ?? '',
      uid: d['uid'] as String? ?? '',
      userName: d['userName'] as String? ?? '',
      stars: (d['stars'] as num?)?.toInt() ?? 3,
      text: d['text'] as String? ?? '',
      status: _parseStatus(d['status'] as String?),
      createdAt: dt,
      rejectReason: d['rejectReason'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'targetType': targetType.value,
        'targetId': targetId,
        'uid': uid,
        'userName': userName,
        'stars': stars,
        'text': text,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        if (rejectReason != null) 'rejectReason': rejectReason,
      };
}
