import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/index.dart';
import '../data/content_repository.dart';
import '../data/default_content.dart';
import '../data/models/feedback_entry.dart';
import '../data/notification_repository.dart';
import '../l10n/app_localizations.dart';
import '../widgets/auth_dialogs.dart';
import '../widgets/home_feedback_carousel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _facultyCtrl = TextEditingController();
  StreamSubscription<User?>? _authSub;
  User? _user;
  bool _guestModalShown = false;

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      setState(() => _user = user);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_user == null && !_guestModalShown) {
        _guestModalShown = true;
        showGuestWelcomeDialog(context);
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _facultyCtrl.dispose();
    super.dispose();
  }

  bool get _isLoggedIn => _user != null;

  Future<void> _runIfAuthed(String feature, VoidCallback action) async {
    if (_isLoggedIn) {
      action();
    } else {
      await showAuthRequiredDialog(context, feature: feature);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/chatbot'),
        backgroundColor: AppColors.primary,
        child: const Icon(
          Icons.chat_bubble_outline_rounded,
          color: Colors.white,
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: _isLoggedIn
            ? _buildSignedInHomeBody(context)
            : _buildGuestHomeBody(context),
      ),
    );
  }

  /// Welcome card fixed under status bar; main feed scrolls below.
  Widget _buildSignedInHomeBody(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Decoration circles + profile card together
        _signedInTopArea(context),
        Expanded(
          child: SingleChildScrollView(
            child: _homeMainScrollContent(context),
          ),
        ),
      ],
    );
  }

  Widget _signedInTopArea(BuildContext context) {
    const big = 168.0;
    const small = 68.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The decorative circles (same as guest) — positioned top-right
        Positioned(
          top: 0,
          right: -44,
          child: Container(
            width: big,
            height: big,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          top: 28,
          right: 52,
          child: Container(
            width: small,
            height: small,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Card on top of the circles
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: _signedInHomeHeader(context),
        ),
      ],
    );
  }

  Widget _buildGuestHomeBody(BuildContext context) {
    return SingleChildScrollView(
      clipBehavior: Clip.none,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerDecoration(context),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _guestWelcomeBar(context),
            ),
          ),
          _homeMainScrollContent(context),
        ],
      ),
    );
  }

  Widget _homeMainScrollContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          _heroSection(context),
          const SizedBox(height: 24),
          _promoCard(context),
          const SizedBox(height: 28),
          _visionMission(context),
          const SizedBox(height: 30),
          _interestingFeatures(context),
          const SizedBox(height: 30),
          _testimonials(context),
          const SizedBox(height: 24),
          _subscribeSection(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Navy + light blue circles (guest home only). Kept inside layout height so
  /// nothing clips from above; [SingleChildScrollView] uses [Clip.none] as well.
  Widget _headerDecoration(BuildContext context) {
    const big = 168.0;
    const small = 68.0;
    return SizedBox(
      height: 8 + big,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topRight,
        children: [
          Positioned(
            top: 8,
            right: -44,
            child: Container(
              width: big,
              height: big,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 36,
            right: 52,
            child: Container(
              width: small,
              height: small,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _guestWelcomeBar(BuildContext context) {
    return _GuestSignInBar(
      onTap: () => showGuestWelcomeDialog(context),
    );
  }

  /// Modern signed-in header banner — greeting left, avatar right.
  Widget _signedInHomeHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = (_user?.displayName?.trim().isNotEmpty ?? false)
        ? _user!.displayName!.trim()
        : (_user?.email?.split('@').first ?? l10n.student);
    final photoUrl = _user?.photoURL;
    final initial = name.isNotEmpty
        ? String.fromCharCode(name.runes.first).toUpperCase()
        : '?';

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? l10n.goodMorning
        : hour < 17
            ? l10n.goodAfternoon
            : l10n.goodEvening;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF2D55C0)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top row: greeting + name  |  avatar
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left: greeting + name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        greeting,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.75),
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (_user?.uid != null)
                  StreamBuilder<int>(
                    stream: NotificationRepository.instance
                        .watchUnreadCount(_user!.uid),
                    builder: (context, snap) {
                      final count = snap.data ?? 0;
                      return IconButton(
                        onPressed: () => context.push('/notifications'),
                        icon: Badge(
                          isLabelVisible: count > 0,
                          label: Text('$count'),
                          child: Icon(
                            Icons.notifications_outlined,
                            color: Colors.white.withValues(alpha: 0.95),
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(width: 4),
                // Right: avatar (taps to /profile)
                GestureDetector(
                  onTap: () => context.push('/profile'),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.55),
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: photoUrl != null && photoUrl.isNotEmpty
                          ? Image.network(
                              photoUrl,
                              fit: BoxFit.cover,
                              width: 58,
                              height: 58,
                              errorBuilder: (_, __, ___) =>
                                  _SignedInAvatarFallback(letter: initial),
                            )
                          : _SignedInAvatarFallback(letter: initial),
                    ),
                  ),
                ),
              ],
            ),
            // Quote below
            const SizedBox(height: 12),
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.homeSignedInTagline,
              style: GoogleFonts.lora(
                fontSize: 12.5,
                height: 1.5,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.85),
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeHeroTitle,
          style: const TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D1B3E),
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              l10n.homeHeroSubtitle,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const Text('⭐', style: TextStyle(fontSize: 20)),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.homeHeroTagline,
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF666666),
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _promoCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: 148,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 8, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFECB3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.school,
                      size: 18,
                      color: Color(0xFFE65100),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.homePromoTitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1E3A8A), Color(0xFF3B5DB5)],
                      ),
                    ),
                    child: const Center(
                      child: Text('🎓', style: TextStyle(fontSize: 64)),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Text(
                        l10n.homeTrustedGuidance,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _visionMission(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _visionMissionItem(
          dotColor: AppColors.primary,
          title: l10n.homeVisionTitle,
          text: l10n.homeVisionBody,
        ),
        const SizedBox(height: 18),
        _visionMissionItem(
          dotColor: const Color(0xFF22C55E),
          title: l10n.homeMissionTitle,
          text: l10n.homeMissionBody,
        ),
      ],
    );
  }

  Widget _visionMissionItem({
    required Color dotColor,
    required String title,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D1B3E),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF555555),
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _interestingFeatures(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final features = <({
      IconData icon,
      String step,
      String title,
      VoidCallback onTap,
    })>[
      (
        icon: Icons.psychology_alt_outlined,
        step: '01',
        title: l10n.homeFeatureSurvey,
        onTap: () => _runIfAuthed(
          l10n.authRequiredSurvey,
          () => context.push('/survey'),
        ),
      ),
      (
        icon: Icons.explore_outlined,
        step: '02',
        title: l10n.homeFeatureExploreUniversities,
        onTap: () => context.go('/explore-universities'),
      ),
      (
        icon: Icons.emoji_events_outlined,
        step: '03',
        title: l10n.homeFeatureCareerInsights,
        onTap: () => context.go('/career-insights'),
      ),
      (
        icon: Icons.compare_arrows_rounded,
        step: '04',
        title: l10n.homeFeatureCompare,
        onTap: () => _runIfAuthed(
          l10n.authRequiredCompare,
          () => context.push('/compare'),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeFeaturesTitle,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D1B3E),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.homeFeaturesSubtitle,
          style: const TextStyle(fontSize: 13, color: Color(0xFF666666)),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.98,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            final f = features[index];
            return _modernFeatureTile(
              icon: f.icon,
              step: f.step,
              title: f.title,
              onTap: f.onTap,
            );
          },
        ),
      ],
    );
  }

  Widget _modernFeatureTile({
    required IconData icon,
    required String step,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                Color(0xFF152E69),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -8,
                top: -8,
                child: Icon(
                  Icons.circle,
                  size: 72,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            step,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: Colors.white.withValues(alpha: 0.95),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: 26,
                        color: Colors.white.withValues(alpha: 0.95),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.25,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.open,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryLight.withValues(alpha: 0.95),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: AppColors.primaryLight.withValues(alpha: 0.95),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _testimonials(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeTestimonialsTitle,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D1B3E),
            height: 1.25,
          ),
        ),
        const SizedBox(height: 20),
        StreamBuilder<List<FeedbackEntry>>(
          stream: ContentRepository.instance.watchFeedbacks(),
          builder: (context, snapshot) {
            final shareRow = Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _runIfAuthed(
                  l10n.authRequiredFeedback,
                  () => context.push('/feedback'),
                ),
                icon: const Icon(Icons.rate_review_outlined, size: 20),
                label: Text(l10n.homeShareFeedback),
              ),
            );

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 200,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  shareRow,
                ],
              );
            }

            if (snapshot.hasError) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.homeReviewsLoadError,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  HomeFeedbackCarousel(entries: DefaultContent.feedbacks),
                  const SizedBox(height: 8),
                  shareRow,
                ],
              );
            }

            final list = snapshot.data ?? [];
            if (list.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      l10n.homeReviewsEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  shareRow,
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeFeedbackCarousel(entries: list),
                const SizedBox(height: 8),
                shareRow,
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _subscribeSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeSubscribeTitle,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D1B3E),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFDDDDDD)),
                  ),
                  child: TextField(
                    controller: _facultyCtrl,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: l10n.homeSubscribeHint,
                      hintStyle: const TextStyle(
                        color: Color(0xFFAAAAAA),
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: () => _saveFacultyInterest(context, l10n),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    elevation: 0,
                  ),
                  child: Text(
                    l10n.browse,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Future<void> _saveFacultyInterest(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final interest = _facultyCtrl.text.trim();
    if (!_isLoggedIn || _user == null) {
      await showAuthRequiredDialog(
        context,
        feature: l10n.homeSubscribeTitle,
      );
      return;
    }
    try {
      await FirebaseFirestore.instance.collection('users').doc(_user!.uid).set(
        {
          if (interest.isNotEmpty) 'facultyInterest': interest,
          'newsletterSubscribedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.homeSubscribeSaved)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.homeSubscribeSignIn)),
        );
      }
    }
  }
}

class _SignedInAvatarFallback extends StatelessWidget {
  const _SignedInAvatarFallback({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2D4A9E), AppColors.primary],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class _GuestSignInBar extends StatelessWidget {
  const _GuestSignInBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withValues(alpha: 0.08),
                AppColors.primary.withValues(alpha: 0.18),
              ],
            ),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primary, Color(0xFF152E69)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_open_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.homeGuestTitle,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppLocalizations.of(context)!.homeGuestSubtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}