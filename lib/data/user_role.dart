import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum UserRole { student, reviewer, uniAdmin, systemAdmin }

extension UserRoleX on UserRole {
  bool get isAdmin =>
      this == UserRole.uniAdmin || this == UserRole.systemAdmin;
  bool get isSystemAdmin => this == UserRole.systemAdmin;

  String get firestoreValue {
    switch (this) {
      case UserRole.reviewer:
        return 'reviewer';
      case UserRole.uniAdmin:
        return 'uni_admin';
      case UserRole.systemAdmin:
        return 'system_admin';
      case UserRole.student:
        return 'student';
    }
  }

  String labelText(bool isAr) {
    switch (this) {
      case UserRole.student:
        return isAr ? 'طالب' : 'Student';
      case UserRole.reviewer:
        return isAr ? 'مراجع' : 'Reviewer';
      case UserRole.uniAdmin:
        return isAr ? 'مشرف جامعة' : 'Uni Admin';
      case UserRole.systemAdmin:
        return isAr ? 'مشرف النظام' : 'System Admin';
    }
  }
}

UserRole parseRole(String? raw) {
  switch (raw) {
    case 'reviewer':
      return UserRole.reviewer;
    case 'uni_admin':
      return UserRole.uniAdmin;
    case 'system_admin':
      return UserRole.systemAdmin;
    default:
      return UserRole.student;
  }
}

class UserRoleService {
  UserRoleService._();
  static final instance = UserRoleService._();

  UserRole? _cached;
  String? _cachedUid;

  Future<UserRole> getRole() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return UserRole.student;
    if (uid == _cachedUid && _cached != null) return _cached!;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      _cached = parseRole(doc.data()?['role'] as String?);
      _cachedUid = uid;
    } catch (_) {
      _cached = UserRole.student;
      _cachedUid = uid;
    }
    return _cached!;
  }

  Stream<UserRole> watchRole() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(UserRole.student);
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      final role = parseRole(doc.data()?['role'] as String?);
      _cached = role;
      _cachedUid = uid;
      return role;
    });
  }

  void invalidate() {
    _cached = null;
    _cachedUid = null;
  }
}
