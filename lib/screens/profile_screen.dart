import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../app_locale.dart';
import '../constants/app_colors.dart';
import '../data/notification_repository.dart';
import '../data/survey_repository.dart';
import '../data/user_role.dart';
import '../l10n/app_localizations.dart';
import '../utils/profile_avatar_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  String _selectedLocale = 'EN';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = _auth.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(
          l10n.profileTitle,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _db.collection('users').doc(user.uid).snapshots(),
        builder: (context, userSnap) {
          if (userSnap.connectionState == ConnectionState.waiting &&
              !userSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = userSnap.data?.data() ?? {};
          final surveyCompletedAt = userData['surveyCompletedAt'];
          final surveyDone = surveyCompletedAt != null;
          final surveyAnswers = SurveyRepository.normalizeAnswers(
            userData['surveyAnswers'] is Map<String, dynamic>
                ? userData['surveyAnswers'] as Map<String, dynamic>
                : null,
          );

          final displayName = user.displayName?.trim().isNotEmpty == true
              ? user.displayName!
              : userData['fullName'] as String? ??
                  userData['displayName'] as String? ??
                  '';
          final email = user.email ?? '';
          final photoUrl = user.photoURL ?? userData['photoURL'] as String?;
          final phone = userData['phone'] as String? ?? '';
          final school = userData['school'] as String? ?? '';
          final city = userData['city'] as String? ?? '';
          final dobRaw = userData['dateOfBirth'] as String?;
          final createdAt = userData['createdAt'];
          final initial = displayName.isNotEmpty
              ? String.fromCharCode(displayName.runes.first).toUpperCase()
              : (email.isNotEmpty ? email[0].toUpperCase() : '?');
          final locale =
              (userData['locale'] as String?)?.toUpperCase() ?? 'EN';
          if (_selectedLocale != locale &&
              (locale == 'EN' || locale == 'AR')) {
            _selectedLocale = locale;
          }
          final role = parseRole(userData['role'] as String?);
          final isAr = locale == 'AR';

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProfileHeaderBanner(l10n: l10n),
                Transform.translate(
                  offset: const Offset(0, -32),
                  child: _avatarCard(
                    context: context,
                    l10n: l10n,
                    photoUrl: photoUrl,
                    initial: initial,
                    displayName: displayName,
                    email: email,
                    surveyDone: surveyDone,
                    uid: user.uid,
                    phone: phone,
                    school: school,
                    city: city,
                    dobRaw: dobRaw,
                    createdAt: createdAt,
                    role: role,
                    isAr: isAr,
                    onSurveyTap: () => _onSurveyBadgeTap(
                      context,
                      surveyDone: surveyDone,
                      uid: user.uid,
                      answers: surveyAnswers,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (!user.emailVerified && user.email != null)
                  _EmailVerificationBanner(
                    l10n: l10n,
                    onResend: () => _resendVerification(context, l10n),
                  ),
                const SizedBox(height: 8),
                _statsRow(context: context, l10n: l10n, uid: user.uid),
                const SizedBox(height: 20),
                _sectionLabel(l10n.profileSectionAccount),
                const SizedBox(height: 8),
                _menuCard(
                  children: [
                    if (role.isAdmin) ...[
                      _SettingsRow(
                        icon: Icons.admin_panel_settings_outlined,
                        label: l10n.profileAdminDashboard,
                        onTap: () => context.push('/admin'),
                      ),
                      const _MenuDivider(),
                    ],
                    _SettingsRow(
                      icon: Icons.person_outline_rounded,
                      label: l10n.profileEditProfile,
                      onTap: () => _showEditProfileSheet(
                        context: context,
                        l10n: l10n,
                        uid: user.uid,
                        currentName: displayName,
                        currentPhotoUrl: photoUrl ?? '',
                        currentPhone: phone,
                        currentSchool: school,
                        currentCity: city,
                      ),
                    ),
                    const _MenuDivider(),
                    _SettingsRow(
                      icon: Icons.lock_outline_rounded,
                      label: l10n.profileChangePassword,
                      onTap: () => _sendPasswordReset(context, email, l10n),
                    ),
                    const _MenuDivider(),
                    _SettingsRow(
                      icon: Icons.notifications_outlined,
                      label: l10n.profileNotifications,
                      onTap: () => context.push('/notifications'),
                    ),
                    const _MenuDivider(),
                    _SettingsRow(
                      icon: Icons.tune_rounded,
                      label: l10n.profileNotificationPrefs,
                      onTap: () => _showNotificationPrefs(context, user.uid, l10n),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _sectionLabel(l10n.profileSectionMyPathify),
                const SizedBox(height: 8),
                _menuCard(
                  children: [
                    _SettingsRow(
                      icon: Icons.auto_awesome_rounded,
                      label: l10n.profileMyRecommendations,
                      onTap: () => _openRecommendations(
                        context,
                        uid: user.uid,
                        answers: surveyAnswers,
                        surveyDone: surveyDone,
                      ),
                    ),
                    const _MenuDivider(),
                    _SettingsRow(
                      icon: Icons.assignment_outlined,
                      label: surveyDone
                          ? l10n.profileRetakeSurvey
                          : l10n.profilePlacementSurvey,
                      onTap: () => context.push('/survey'),
                    ),
                    const _MenuDivider(),
                    _SettingsRow(
                      icon: Icons.compare_arrows_rounded,
                      label: l10n.profileCompareColleges,
                      onTap: () => context.push('/compare'),
                    ),
                    const _MenuDivider(),
                    _SettingsRow(
                      icon: Icons.explore_outlined,
                      label: l10n.profileExploreUniversities,
                      onTap: () => context.push('/explore-universities'),
                    ),
                    const _MenuDivider(),
                    _SettingsRow(
                      icon: Icons.search_rounded,
                      label: l10n.profileSearchColleges,
                      onTap: () => context.go('/search'),
                    ),
                    const _MenuDivider(),
                    _assistantRow(context, l10n),
                  ],
                ),
                const SizedBox(height: 20),
                _sectionLabel(l10n.profileSectionSupport),
                const SizedBox(height: 8),
                _menuCard(
                  children: [
                    _SettingsRow(
                      icon: Icons.rate_review_outlined,
                      label: l10n.profileSendFeedback,
                      onTap: () => context.push('/feedback'),
                    ),
                    const _MenuDivider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.language_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.language,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0D1B3E),
                              ),
                            ),
                          ),
                          _LocaleToggle(
                            selected: _selectedLocale,
                            onChanged: (val) async {
                              setState(() => _selectedLocale = val);
                              await _db.collection('users').doc(user.uid).set(
                                {'locale': val.toLowerCase()},
                                SetOptions(merge: true),
                              );
                              pathifyLocale.value = Locale(val.toLowerCase());
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _sectionLabel(l10n.profileSectionPrivacy),
                const SizedBox(height: 8),
                _menuCard(
                  children: [
                    _SettingsRow(
                      icon: Icons.download_outlined,
                      label: l10n.profileExportData,
                      onTap: () => _exportUserData(context, user.uid, l10n),
                    ),
                    const _MenuDivider(),
                    _SettingsRow(
                      icon: Icons.delete_forever_outlined,
                      label: l10n.profileDeleteAccount,
                      onTap: () => _deleteAccount(context, user, l10n),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _signOutButton(context, l10n),
              ],
            ),
          );
        },
      ),
    );
  }

  void _onSurveyBadgeTap(
    BuildContext context, {
    required bool surveyDone,
    required String uid,
    required Map<String, dynamic> answers,
  }) {
    if (surveyDone && answers.isNotEmpty) {
      _openRecommendations(
        context,
        uid: uid,
        answers: answers,
        surveyDone: true,
      );
    } else {
      context.push('/survey');
    }
  }

  Future<void> _openRecommendations(
    BuildContext context, {
    required String uid,
    required Map<String, dynamic> answers,
    required bool surveyDone,
  }) async {
    if (!surveyDone || answers.isEmpty) {
      context.push('/survey');
      return;
    }
    context.push(
      '/recommendations',
      extra: {'uid': uid, 'answers': answers},
    );
  }

  Future<void> _sendPasswordReset(
    BuildContext context,
    String email,
    AppLocalizations l10n,
  ) async {
    if (email.isEmpty) return;
    try {
      await _auth.sendPasswordResetEmail(email: email);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profilePasswordResetSent)),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? l10n.resetCouldNotSend)),
        );
      }
    }
  }

  Future<void> _resendVerification(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileVerificationSent)),
        );
      }
    } catch (_) {}
  }

  Future<void> _showNotificationPrefs(
    BuildContext context,
    String uid,
    AppLocalizations l10n,
  ) async {
    final prefs = await NotificationRepository.instance.getPreferences(uid);
    var essential = prefs['essentialAlerts'] != false;
    var marketing = prefs['marketingAlerts'] != false;

    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialog) {
          return AlertDialog(
            title: Text(l10n.profileNotificationPrefs),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: Text(l10n.profileEssentialAlerts),
                  value: essential,
                  onChanged: (v) => setDialog(() => essential = v),
                ),
                SwitchListTile(
                  title: Text(l10n.profileMarketingAlerts),
                  value: marketing,
                  onChanged: (v) => setDialog(() => marketing = v),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () async {
                  await NotificationRepository.instance.savePreferences(
                    uid,
                    essentialAlerts: essential,
                    marketingAlerts: marketing,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _exportUserData(
    BuildContext context,
    String uid,
    AppLocalizations l10n,
  ) async {
    try {
      final userDoc = await _db.collection('users').doc(uid).get();
      final favorites = await _db
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .get();
      final stories = await _db
          .collection('users')
          .doc(uid)
          .collection('savedStories')
          .get();
      final reviews = await _db
          .collection('reviews')
          .where('uid', isEqualTo: uid)
          .get();

      final payload = {
        'exportedAt': DateTime.now().toIso8601String(),
        'profile': userDoc.data(),
        'favorites': favorites.docs.map((d) => d.data()).toList(),
        'savedStories': stories.docs.map((d) => d.data()).toList(),
        'reviews': reviews.docs.map((d) => d.data()).toList(),
      };

      await Share.share(
        const JsonEncoder.withIndent('  ').convert(payload),
        subject: 'Pathify data export',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileExportSuccess)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Export failed.')),
        );
      }
    }
  }

  Future<void> _deleteAccount(
    BuildContext context,
    User user,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profileDeleteConfirmTitle),
        content: Text(l10n.profileDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.profileDeleteAccount),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final uid = user.uid;
      for (final sub in [
        'favorites',
        'savedStories',
        'chat_messages',
        'notifications',
      ]) {
        final snap = await _db.collection('users').doc(uid).collection(sub).get();
        for (final doc in snap.docs) {
          await doc.reference.delete();
        }
      }
      await _db.collection('users').doc(uid).delete();
      await user.delete();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileDeleteSuccess)),
        );
        context.go('/welcome');
      }
    } on FirebaseAuthException catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileDeleteError)),
        );
      }
    }
  }

  String _formatDob(String? iso, AppLocalizations l10n) {
    if (iso == null || iso.isEmpty) return l10n.profileNotSet;
    try {
      final d = DateTime.parse(iso);
      return '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return iso;
    }
  }

  String _formatMemberSince(dynamic ts, AppLocalizations l10n) {
    if (ts is Timestamp) {
      final d = ts.toDate();
      return '${d.month}/${d.year}';
    }
    return l10n.profileNotSet;
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  Widget _menuCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _avatarCard({
    required BuildContext context,
    required AppLocalizations l10n,
    required String? photoUrl,
    required String initial,
    required String displayName,
    required String email,
    required bool surveyDone,
    required String uid,
    required String phone,
    required String school,
    required String city,
    required String? dobRaw,
    required dynamic createdAt,
    required UserRole role,
    required bool isAr,
    required VoidCallback onSurveyTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    width: 3,
                  ),
                ),
                child: ClipOval(
                  child: photoUrl != null && photoUrl.isNotEmpty
                      ? Image.network(
                          photoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _AvatarFallback(initial: initial),
                        )
                      : _AvatarFallback(initial: initial),
                ),
              ),
              GestureDetector(
                onTap: () => _showEditProfileSheet(
                  context: context,
                  l10n: l10n,
                  uid: uid,
                  currentName: displayName,
                  currentPhotoUrl: photoUrl ?? '',
                  currentPhone: phone,
                  currentSchool: school,
                  currentCity: city,
                ),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            displayName.isNotEmpty ? displayName : l10n.student,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D1B3E),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF888888),
            ),
          ),
          const SizedBox(height: 8),
          _RoleBadge(role: role, isAr: isAr),
          const SizedBox(height: 2),
          Text(
            '${l10n.profileMemberSince}: ${_formatMemberSince(createdAt, l10n)}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          _infoGrid(
            l10n: l10n,
            phone: phone,
            school: school,
            city: city,
            dob: _formatDob(dobRaw, l10n),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onSurveyTap,
            child: _SurveyBadge(done: surveyDone, l10n: l10n),
          ),
        ],
      ),
    );
  }

  Widget _infoGrid({
    required AppLocalizations l10n,
    required String phone,
    required String school,
    required String city,
    required String dob,
  }) {
    Widget cell(IconData icon, String label, String value) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value.isNotEmpty ? value : l10n.profileNotSet,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0D1B3E),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            cell(Icons.school_outlined, l10n.profileSchool, school),
            const SizedBox(width: 8),
            cell(Icons.location_city_outlined, l10n.profileCity, city),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            cell(Icons.phone_outlined, l10n.profilePhone, phone),
            const SizedBox(width: 8),
            cell(
              Icons.cake_outlined,
              l10n.dateOfBirth,
              dob,
            ),
          ],
        ),
      ],
    );
  }

  Widget _statsRow({
    required BuildContext context,
    required AppLocalizations l10n,
    required String uid,
  }) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: l10n.profileFavorites,
            stream: _db
                .collection('users')
                .doc(uid)
                .collection('favorites')
                .snapshots()
                .map((s) => s.docs.length),
            icon: Icons.favorite_rounded,
            iconColor: const Color(0xFFE53935),
            onTap: () => context.push('/profile/favorites'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: l10n.profileSavedStories,
            stream: _db
                .collection('users')
                .doc(uid)
                .collection('savedStories')
                .snapshots()
                .map((s) => s.docs.length),
            icon: Icons.bookmark_rounded,
            iconColor: AppColors.primary,
            onTap: () => context.push('/profile/saved-stories'),
          ),
        ),
      ],
    );
  }

  Widget _assistantRow(BuildContext context, AppLocalizations l10n) {
    return _SettingsRow(
      icon: Icons.chat_bubble_outline_rounded,
      label: l10n.profileAssistant,
      subtitle: l10n.profileAssistantSubtitle,
      onTap: () => context.push('/chatbot'),
    );
  }

  Widget _signOutButton(BuildContext context, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          await _auth.signOut();
          if (context.mounted) context.go('/welcome');
        },
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: Text(
          l10n.profileSignOut,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD32F2F),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Future<void> _showEditProfileSheet({
    required BuildContext context,
    required AppLocalizations l10n,
    required String uid,
    required String currentName,
    required String currentPhotoUrl,
    required String currentPhone,
    required String currentSchool,
    required String currentCity,
  }) async {
    final nameCtrl = TextEditingController(text: currentName);
    final photoCtrl = TextEditingController(text: currentPhotoUrl);
    final phoneCtrl = TextEditingController(text: currentPhone);
    final schoolCtrl = TextEditingController(text: currentSchool);
    final cityCtrl = TextEditingController(text: currentCity);
    Uint8List? pendingPhotoBytes;
    var saving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> pickPhoto(ImageSource source) async {
            try {
              final file = await ImagePicker().pickImage(
                source: source,
                maxWidth: 1600,
                maxHeight: 1600,
                imageQuality: 85,
              );
              if (file == null || !ctx.mounted) return;
              final bytes = await file.readAsBytes();
              setSheetState(() => pendingPhotoBytes = bytes);
            } catch (_) {
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(l10n.photoPickError)),
                );
              }
            }
          }

          Future<void> openPhotoSheet() async {
            final choice = await showModalBottomSheet<String>(
              context: ctx,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              builder: (inner) => SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.photo_library_outlined),
                      title: Text(l10n.chooseFromGallery),
                      onTap: () => Navigator.pop(inner, 'gallery'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.camera_alt_outlined),
                      title: Text(l10n.takePhoto),
                      onTap: () => Navigator.pop(inner, 'camera'),
                    ),
                    if (pendingPhotoBytes != null)
                      ListTile(
                        leading: Icon(
                          Icons.delete_outline,
                          color: Colors.red.shade700,
                        ),
                        title: Text(
                          l10n.removePhoto,
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                        onTap: () => Navigator.pop(inner, 'remove'),
                      ),
                  ],
                ),
              ),
            );
            if (!ctx.mounted || choice == null) return;
            switch (choice) {
              case 'gallery':
                await pickPhoto(ImageSource.gallery);
              case 'camera':
                await pickPhoto(ImageSource.camera);
              case 'remove':
                setSheetState(() => pendingPhotoBytes = null);
            }
          }

          final ImageProvider? previewImage;
          if (pendingPhotoBytes != null) {
            previewImage = MemoryImage(pendingPhotoBytes!);
          } else if (currentPhotoUrl.isNotEmpty) {
            previewImage = NetworkImage(currentPhotoUrl);
          } else {
            previewImage = null;
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.profileEditProfile,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D1B3E),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: saving ? null : openPhotoSheet,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.12),
                          backgroundImage: previewImage,
                          child: previewImage == null
                              ? const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    l10n.profilePhotoHint,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),
                _sheetField(
                  controller: nameCtrl,
                  label: l10n.profileDisplayName,
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 14),
                _sheetField(
                  controller: photoCtrl,
                  label: l10n.profilePhotoUrlOptional,
                  icon: Icons.link_rounded,
                ),
                const SizedBox(height: 14),
                _sheetField(
                  controller: phoneCtrl,
                  label: l10n.profilePhone,
                  icon: Icons.phone_outlined,
                ),
                const SizedBox(height: 14),
                _sheetField(
                  controller: schoolCtrl,
                  label: l10n.profileSchool,
                  icon: Icons.school_outlined,
                ),
                const SizedBox(height: 14),
                _sheetField(
                  controller: cityCtrl,
                  label: l10n.profileCity,
                  icon: Icons.location_city_outlined,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            setSheetState(() => saving = true);
                            final name = nameCtrl.text.trim();
                            var photo = photoCtrl.text.trim();
                            try {
                              if (pendingPhotoBytes != null) {
                                photo = await ProfileAvatarStorage.uploadJpeg(
                                  pendingPhotoBytes!,
                                  uid,
                                );
                              }
                              if (name.isNotEmpty) {
                                await _auth.currentUser?.updateDisplayName(name);
                              }
                              if (photo.isNotEmpty) {
                                await _auth.currentUser?.updatePhotoURL(photo);
                              }
                              await _db.collection('users').doc(uid).set(
                                {
                                  if (name.isNotEmpty) ...{
                                    'displayName': name,
                                    'fullName': name,
                                  },
                                  if (photo.isNotEmpty) ...{
                                    'photoURL': photo,
                                    'hasProfilePhoto': true,
                                  },
                                  'phone': phoneCtrl.text.trim(),
                                  'school': schoolCtrl.text.trim(),
                                  'city': cityCtrl.text.trim(),
                                  'updatedAt': FieldValue.serverTimestamp(),
                                },
                                SetOptions(merge: true),
                              );
                              if (ctx.mounted) Navigator.of(ctx).pop();
                              if (mounted) setState(() {});
                            } catch (_) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n.accountCreatedPhotoUploadFailed,
                                    ),
                                  ),
                                );
                              }
                            } finally {
                              if (ctx.mounted) {
                                setSheetState(() => saving = false);
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.saveChanges,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sheetField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role, required this.isAr});
  final UserRole role;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final (color, bg) = switch (role) {
      UserRole.systemAdmin => (
          const Color(0xFF6A1B9A),
          const Color(0xFFF3E5F5)
        ),
      UserRole.uniAdmin => (
          const Color(0xFF1565C0),
          const Color(0xFFE3F2FD)
        ),
      UserRole.reviewer => (
          const Color(0xFF2E7D32),
          const Color(0xFFE8F5E9)
        ),
      UserRole.student => (
          AppColors.primary,
          AppColors.primary.withValues(alpha: 0.1)
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        role.labelText(isAr),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.initial});
  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _SurveyBadge extends StatelessWidget {
  const _SurveyBadge({required this.done, required this.l10n});
  final bool done;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: done
            ? const Color(0xFFE8F5E9)
            : const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: done
              ? const Color(0xFF4CAF50)
              : const Color(0xFFFFC107),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.schedule_rounded,
            size: 16,
            color: done
                ? const Color(0xFF2E7D32)
                : const Color(0xFFF57F17),
          ),
          const SizedBox(width: 6),
          Text(
            done ? l10n.profileSurveyComplete : l10n.profileSurveyPending,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: done
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFFF57F17),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeaderBanner extends StatelessWidget {
  const _ProfileHeaderBanner({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF3949AB)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
    );
  }
}

class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, indent: 56, endIndent: 16);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.stream,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String label;
  final Stream<int> stream;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StreamBuilder<int>(
                      stream: stream,
                      builder: (context, snap) => Text(
                        '${snap.data ?? 0}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D1B3E),
                        ),
                      ),
                    ),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF888888),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade400,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D1B3E),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        height: 1.25,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFFAAAAAA),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocaleToggle extends StatelessWidget {
  const _LocaleToggle({required this.selected, required this.onChanged});

  final String selected;
  final void Function(String) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['EN', 'AR'].map((lang) {
          final isActive = selected == lang;
          return GestureDetector(
            onTap: () => onChanged(lang),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                lang,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.white : const Color(0xFF888888),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _EmailVerificationBanner extends StatelessWidget {
  const _EmailVerificationBanner({
    required this.l10n,
    required this.onResend,
  });

  final AppLocalizations l10n;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: Row(
        children: [
          const Icon(Icons.mark_email_unread_outlined, color: Color(0xFFF57F17)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.profileVerifyEmailBanner,
              style: const TextStyle(fontSize: 12.5, height: 1.35),
            ),
          ),
          TextButton(onPressed: onResend, child: Text(l10n.profileResendVerification)),
        ],
      ),
    );
  }
}
