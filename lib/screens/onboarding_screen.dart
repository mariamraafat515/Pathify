import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../l10n/app_localizations.dart';

/// 3-page feature tour shown after Welcome. Finish → `/home` (guest mode).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const String _logoAsset = 'assets/images/logo.png';
  final PageController _pageController = PageController();
  int _index = 0;

  List<_OnboardingPageData> _pages(AppLocalizations l10n) => [
        _OnboardingPageData(
          icon: Icons.travel_explore_rounded,
          accent: AppColors.primary,
          tagLabel: l10n.onboardingPage1Tag,
          title: l10n.onboardingPage1Title,
          body: l10n.onboardingPage1Body,
        ),
        _OnboardingPageData(
          icon: Icons.compare_arrows_rounded,
          accent: const Color(0xFF22C55E),
          tagLabel: l10n.onboardingPage2Tag,
          title: l10n.onboardingPage2Title,
          body: l10n.onboardingPage2Body,
        ),
        _OnboardingPageData(
          icon: Icons.auto_awesome_rounded,
          accent: const Color(0xFFFB923C),
          tagLabel: l10n.onboardingPage3Tag,
          title: l10n.onboardingPage3Title,
          body: l10n.onboardingPage3Body,
        ),
      ];

  bool _isLast(AppLocalizations l10n) => _index == _pages(l10n).length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next(AppLocalizations l10n) {
    if (_isLast(l10n)) {
      _finish();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _finish() {
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pages = _pages(l10n);
    final mq = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: logo (left) + skip (right)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Image.asset(
                    _logoAsset,
                    width: 76,
                    height: 38,
                    fit: BoxFit.contain,
                    // Keep original PNG alpha exactly as exported.
                    filterQuality: FilterQuality.none,
                    isAntiAlias: true,
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      l10n.onboardingSkip,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _OnboardingPage(
                  data: pages[i],
                  viewportHeight: mq.height,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: Column(
                children: [
                  _DotsIndicator(count: pages.length, current: _index),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      AnimatedOpacity(
                        opacity: _index == 0 ? 0 : 1,
                        duration: const Duration(milliseconds: 200),
                        child: TextButton(
                          onPressed: _index == 0
                              ? null
                              : () {
                                  _pageController.previousPage(
                                    duration:
                                        const Duration(milliseconds: 320),
                                    curve: Curves.easeOutCubic,
                                  );
                                },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            l10n.back,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      _PrimaryPillButton(
                        label: _isLast(l10n)
                            ? l10n.onboardingGetStarted
                            : l10n.next,
                        icon: _isLast(l10n)
                            ? Icons.rocket_launch_rounded
                            : Icons.arrow_forward_rounded,
                        onTap: () => _next(l10n),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.accent,
    required this.tagLabel,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color accent;
  final String tagLabel;
  final String title;
  final String body;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data, required this.viewportHeight});

  final _OnboardingPageData data;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    final illustrationSize = (viewportHeight * 0.32).clamp(220.0, 320.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Center(
            child: _IllustrationOrb(
              icon: data.icon,
              accent: data.accent,
              size: illustrationSize,
            ),
          ),
          const SizedBox(height: 36),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: data.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              data.tagLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: data.accent,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            data.title,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1.15,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            data.body,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.55,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}

/// Layered gradient circles + accent icon — a modern "hero" illustration.
class _IllustrationOrb extends StatelessWidget {
  const _IllustrationOrb({
    required this.icon,
    required this.accent,
    required this.size,
  });

  final IconData icon;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft outer halo
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  accent.withValues(alpha: 0.16),
                  accent.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 1.0],
              ),
            ),
          ),
          // Inner gradient disc
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: 0.22),
                      accent.withValues(alpha: 0.05),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.22),
                      blurRadius: 38,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Decorative orbiting dots
          Positioned(
            top: size * 0.12,
            right: size * 0.18,
            child: _OrbitDot(color: accent, diameter: 14),
          ),
          Positioned(
            bottom: size * 0.18,
            left: size * 0.16,
            child: _OrbitDot(
              color: accent.withValues(alpha: 0.6),
              diameter: 10,
            ),
          ),
          Positioned(
            top: size * 0.36,
            left: size * 0.1,
            child: _OrbitDot(
              color: accent.withValues(alpha: 0.4),
              diameter: 7,
            ),
          ),
          // Center icon plate
          Container(
            width: size * 0.42,
            height: size * 0.42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [accent, _darken(accent, 0.18)],
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.45),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: size * 0.22,
              color: Colors.white.withValues(alpha: 0.95),
            ),
          ),
        ],
      ),
    );
  }

  static Color _darken(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    final l = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(l).toColor();
  }
}

class _OrbitDot extends StatelessWidget {
  const _OrbitDot({required this.color, required this.diameter});

  final Color color;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 26 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary
                : AppColors.primary.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}

class _PrimaryPillButton extends StatelessWidget {
  const _PrimaryPillButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, Color(0xFF152E69)],
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.4),
          blurRadius: 14,
          offset: const Offset(0, 8),
        ),
      ],
    );

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: decoration,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Icon(icon, size: 18, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
