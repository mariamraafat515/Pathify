import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';

/// Logo scales in, then wayfinding orbs fly out from the brand — then route by auth.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Duration _logoPhase = Duration(milliseconds: 1000);
  static const Duration _burstPhase = Duration(milliseconds: 1200);

  late AnimationController _logoController;
  late AnimationController _burstController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  Timer? _navTimer;

  static const String _logoAsset = 'assets/images/logo.png';

  static const List<IconData> _orbitIcons = [
    Icons.explore_rounded,
    Icons.school_rounded,
    Icons.auto_graph_rounded,
    Icons.route_rounded,
    Icons.psychology_alt_rounded,
  ];

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: _logoPhase,
    );

    _burstController = AnimationController(
      vsync: this,
      duration: _burstPhase,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _logoController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _burstController.forward();
      }
    });

    _logoController.forward();

    _navTimer = Timer(AppDimensions.splashDelay, () {
      if (!mounted) return;
      final loggedIn = FirebaseAuth.instance.currentUser != null;
      if (loggedIn) {
        context.go('/home');
      } else {
        context.go('/welcome');
      }
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _logoController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  Widget _orbitOrb({
    required int index,
    required double angleRad,
    required double maxTravel,
    required IconData icon,
  }) {
    final staggerStart = 0.04 + index * 0.07;
    final staggerEnd = (0.82 + index * 0.025).clamp(0.0, 1.0);
    final interval = Interval(staggerStart, staggerEnd, curve: Curves.easeOutCubic);

    return AnimatedBuilder(
      animation: _burstController,
      builder: (context, child) {
        final rawT = interval.transform(_burstController.value);
        // Avoid easeOutBack overshoot — it was pulling orbs back into the logo art.
        final easedDist = Curves.easeOutCubic.transform(rawT.clamp(0.0, 1.0));
        final dist = maxTravel * easedDist;
        final dx = math.cos(angleRad) * dist;
        final dy = math.sin(angleRad) * dist;
        final opacity = Curves.easeOut.transform(rawT.clamp(0.0, 1.0));
        final scale = 0.35 + 0.65 * easedDist;

        return Transform.translate(
          offset: Offset(dx, dy),
          child: Opacity(
            opacity: opacity,
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
      child: _OrbIcon(icon: icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.sizeOf(context);
    final logoWidth = (mq.width * AppDimensions.logoSplashWidthFactor).clamp(
      AppDimensions.logoSplashMinWidth,
      AppDimensions.logoSplashMaxWidth,
    );

    final shortest = math.min(mq.width, mq.height);
    // Push orbits past half the logo width so icons don't clash with the wordmark/shield.
    final travel = math
        .max(
          shortest * 0.34,
          logoWidth * 0.50 + 56,
        )
        .clamp(128.0, 195.0);

    final scheme = Theme.of(context).colorScheme;
    final splashScheme = scheme.copyWith(surface: AppColors.bgLight);

    const startAngle = -math.pi / 2;
    final step = 2 * math.pi / _orbitIcons.length;

    return Theme(
      data: Theme.of(context).copyWith(colorScheme: splashScheme),
      child: Scaffold(
        backgroundColor: AppColors.bgLight,
        body: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 1.05,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.09),
                    AppColors.primaryLight.withValues(alpha: 0.22),
                    AppColors.bgLight,
                  ],
                  stops: const [0.0, 0.38, 1.0],
                ),
              ),
            ),
            CustomPaint(
              painter: _SoftGridPainter(color: AppColors.primary.withValues(alpha: 0.04)),
              child: const SizedBox.expand(),
            ),
            Center(
              child: SizedBox(
                width: mq.width,
                height: mq.height * 0.55,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < _orbitIcons.length; i++)
                      _orbitOrb(
                        index: i,
                        angleRad: startAngle + step * i,
                        maxTravel: travel,
                        icon: _orbitIcons[i],
                      ),
                    AnimatedBuilder(
                      animation: _logoController,
                      builder: (context, _) {
                        return Opacity(
                          opacity: _fadeAnimation.value,
                          child: Transform.scale(
                            scale: _scaleAnimation.value,
                            alignment: Alignment.center,
                            filterQuality: FilterQuality.medium,
                            child: SizedBox(
                              width: logoWidth,
                              child: Image.asset(
                                _logoAsset,
                                width: logoWidth,
                                fit: BoxFit.contain,
                                // Keep original PNG alpha exactly as exported.
                                filterQuality: FilterQuality.none,
                                isAntiAlias: true,
                                gaplessPlayback: true,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrbIcon extends StatelessWidget {
  const _OrbIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2D4A9E),
            AppColors.primary,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 22,
        color: Colors.white.withValues(alpha: 0.95),
      ),
    );
  }
}

/// Very subtle perspective grid — reads “paths / navigation” without clutter.
class _SoftGridPainter extends CustomPainter {
  _SoftGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const spacing = 42.0;
    for (double x = 0; x < size.width + spacing; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height * 0.35, size.height), paint);
    }
    for (double y = 0; y < size.height + spacing; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + size.width * 0.08), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SoftGridPainter oldDelegate) =>
      oldDelegate.color != color;
}
