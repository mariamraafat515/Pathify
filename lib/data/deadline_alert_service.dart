import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_repository.dart';

/// Writes one in-app deadline alert per user per academic cycle (REQ-5.6.x stub).
///
/// Push/email would require FCM + Cloud Scheduler; this delivers the essential
/// alert channel defined in profile preferences without extra Firebase setup.
abstract final class DeadlineAlertService {
  DeadlineAlertService._();

  static const _prefKey = 'deadline_alert_2026_sent';

  static Future<void> maybeSendAdmissionDeadlineAlert() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final prefs = await NotificationRepository.instance.getPreferences(uid);
    if (prefs['essentialAlerts'] == false) return;

    final sp = await SharedPreferences.getInstance();
    if (sp.getBool(_prefKey) == true) return;

    await NotificationRepository.instance.createForUser(
      uid,
      title: 'AASTMT admissions reminder',
      body:
          'Undergraduate application deadlines for AASTMT typically close in '
          'late July. Review programs, compare costs, and check admission '
          'requirements at https://www.aast.edu/en/admissions/',
      type: 'deadline_admission',
      targetRoute: '/explore-universities',
    );

    await sp.setBool(_prefKey, true);
  }
}
