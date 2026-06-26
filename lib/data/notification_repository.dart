import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/app_notification.dart';

class NotificationRepository {
  NotificationRepository._();
  static final instance = NotificationRepository._();

  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  Stream<List<AppNotification>> watchNotifications(String uid) {
    return _col(uid).snapshots().map((s) {
      final list =
          s.docs.map((d) => AppNotification.fromFirestore(d)).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<int> watchUnreadCount(String uid) {
    return watchNotifications(uid).map(
      (list) => list.where((n) => !n.read).length,
    );
  }

  Future<void> createForUser(
    String uid, {
    required String title,
    required String body,
    required String type,
    String? targetRoute,
  }) async {
    await _col(uid).add(
      AppNotification(
        id: '',
        title: title,
        body: body,
        type: type,
        read: false,
        createdAt: DateTime.now(),
        targetRoute: targetRoute,
      ).toMap(),
    );
  }

  Future<void> markRead(String uid, String notificationId) {
    return _col(uid).doc(notificationId).update({'read': true});
  }

  Future<void> markAllRead(String uid) async {
    final snap = await _col(uid).where('read', isEqualTo: false).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  Future<Map<String, dynamic>> getPreferences(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final prefs = doc.data()?['notificationPrefs'];
    if (prefs is Map<String, dynamic>) return prefs;
    return {'essentialAlerts': true, 'marketingAlerts': true};
  }

  Future<void> savePreferences(
    String uid, {
    required bool essentialAlerts,
    required bool marketingAlerts,
  }) {
    return _db.collection('users').doc(uid).set(
      {
        'notificationPrefs': {
          'essentialAlerts': essentialAlerts,
          'marketingAlerts': marketingAlerts,
        },
      },
      SetOptions(merge: true),
    );
  }

  Future<void> notifyReviewApproved({
    required String reviewerUid,
    required String targetLabel,
  }) {
    return createForUser(
      reviewerUid,
      title: 'Review approved',
      body: 'Your review for $targetLabel is now published.',
      type: 'review_approved',
    );
  }

  Future<void> notifyReviewRejected({
    required String reviewerUid,
    required String targetLabel,
    String? reason,
  }) {
    final suffix =
        reason != null && reason.isNotEmpty ? ' Reason: $reason' : '';
    return createForUser(
      reviewerUid,
      title: 'Review not published',
      body: 'Your review for $targetLabel was not approved.$suffix',
      type: 'review_rejected',
    );
  }

  String? get currentUid => FirebaseAuth.instance.currentUser?.uid;
}
