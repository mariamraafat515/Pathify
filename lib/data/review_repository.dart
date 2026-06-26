import 'package:cloud_firestore/cloud_firestore.dart';

import 'audit_log_repository.dart';
import 'models/review.dart';
import 'notification_repository.dart';

class ReviewRepository {
  ReviewRepository._();
  static final instance = ReviewRepository._();

  final _db = FirebaseFirestore.instance;

  // Streams all approved reviews for a target; sorts client-side to avoid
  // requiring a composite Firestore index (status + createdAt).
  Stream<List<Review>> watchApprovedReviews(
    ReviewTargetType type,
    String targetId,
  ) {
    return _db
        .collection('reviews')
        .where('targetType', isEqualTo: type.value)
        .where('targetId', isEqualTo: targetId)
        .snapshots()
        .map((s) {
      final list = s.docs
          .map((d) => Review.fromFirestore(d))
          .where((r) => r.status == ReviewStatus.approved)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // Streams all pending reviews for the admin dashboard.
  Stream<List<Review>> watchPendingReviews() {
    return _db
        .collection('reviews')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => Review.fromFirestore(d)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> submitReview(Review review) {
    return _db.collection('reviews').add(review.toMap());
  }

  Future<void> approveReview(
    String reviewId, {
    required ReviewTargetType targetType,
    required String targetId,
  }) async {
    final snap = await _db.collection('reviews').doc(reviewId).get();
    final review = snap.exists ? Review.fromFirestore(snap) : null;

    await _db
        .collection('reviews')
        .doc(reviewId)
        .update({'status': 'approved'});
    await _recomputeAggregate(targetType, targetId);

    await AuditLogRepository.instance.log(
      action: 'review_approved',
      targetType: targetType.value,
      targetId: targetId,
      detail: reviewId,
    );

    if (review != null) {
      await NotificationRepository.instance.notifyReviewApproved(
        reviewerUid: review.uid,
        targetLabel: targetId,
      );
    }
  }

  Future<void> rejectReview(String reviewId, {String? reason}) async {
    final snap = await _db.collection('reviews').doc(reviewId).get();
    final review = snap.exists ? Review.fromFirestore(snap) : null;

    await _db.collection('reviews').doc(reviewId).update({
      'status': 'rejected',
      if (reason != null && reason.isNotEmpty) 'rejectReason': reason,
    });

    await AuditLogRepository.instance.log(
      action: 'review_rejected',
      targetType: review?.targetType.value ?? 'review',
      targetId: review?.targetId ?? reviewId,
      detail: reason,
    );

    if (review != null) {
      await NotificationRepository.instance.notifyReviewRejected(
        reviewerUid: review.uid,
        targetLabel: review.targetId,
        reason: reason,
      );
    }
  }

  Future<bool> hasUserReviewed(
    String uid,
    ReviewTargetType type,
    String targetId,
  ) async {
    final q = await _db
        .collection('reviews')
        .where('uid', isEqualTo: uid)
        .where('targetType', isEqualTo: type.value)
        .where('targetId', isEqualTo: targetId)
        .limit(1)
        .get();
    return q.docs.isNotEmpty;
  }

  Future<void> _recomputeAggregate(
    ReviewTargetType type,
    String targetId,
  ) async {
    final q = await _db
        .collection('reviews')
        .where('targetType', isEqualTo: type.value)
        .where('targetId', isEqualTo: targetId)
        .where('status', isEqualTo: 'approved')
        .get();

    if (q.docs.isEmpty) return;

    final total = q.docs.fold<int>(
      0,
      (acc, d) => acc + ((d.data()['stars'] as num?)?.toInt() ?? 0),
    );
    final avg = total / q.docs.length;

    final collectionName = switch (type) {
      ReviewTargetType.college => 'aastmt_colleges',
      ReviewTargetType.university => 'universities',
      ReviewTargetType.institution => 'arab_institutions',
    };

    await _db.collection(collectionName).doc(targetId).set(
      {
        'aggregateRating': double.parse(avg.toStringAsFixed(1)),
        'reviewCount': q.docs.length,
      },
      SetOptions(merge: true),
    );
  }
}
