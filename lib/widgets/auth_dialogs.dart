import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../l10n/app_localizations.dart';

/// Centered modal shown to guests on the Home screen with a clear Login/Sign Up
/// choice. Tapping the close button continues browsing as a guest.
Future<void> showGuestWelcomeDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) => _AuthChoiceDialog(
      title: l10n.authUnlockTitle,
      subtitle: l10n.authUnlockSubtitle,
      closeHint: l10n.authContinueGuest,
      loginLabel: l10n.logIn,
      signupLabel: l10n.createAccount,
    ),
  );
}

/// Lighter modal shown when a guest taps a gated feature.
Future<void> showAuthRequiredDialog(
  BuildContext context, {
  required String feature,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) => _AuthChoiceDialog(
      title: l10n.authRequiredTitle,
      subtitle: l10n.authRequiredSubtitle(feature),
      closeHint: l10n.authNotNow,
      loginLabel: l10n.logIn,
      signupLabel: l10n.signUp,
    ),
  );
}

class _AuthChoiceDialog extends StatelessWidget {
  const _AuthChoiceDialog({
    required this.title,
    required this.subtitle,
    required this.closeHint,
    required this.loginLabel,
    required this.signupLabel,
  });

  final String title;
  final String subtitle;
  final String closeHint;
  final String loginLabel;
  final String signupLabel;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: _DialogBody(
          title: title,
          subtitle: subtitle,
          closeHint: closeHint,
          loginLabel: loginLabel,
          signupLabel: signupLabel,
        ),
      ),
    );
  }
}

class _DialogBody extends StatelessWidget {
  const _DialogBody({
    required this.title,
    required this.subtitle,
    required this.closeHint,
    required this.loginLabel,
    required this.signupLabel,
  });

  final String title;
  final String subtitle;
  final String closeHint;
  final String loginLabel;
  final String signupLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative top blob
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Container(
              height: 120,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, Color(0xFF152E69)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -30,
                    right: -10,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 18,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                  const Positioned.fill(
                    child: Center(
                      child: Icon(
                        Icons.lock_open_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Close button (X) top-right
          Positioned(
            top: 10,
            right: 10,
            child: _CircleIconButton(
              icon: Icons.close_rounded,
              tooltip: closeHint,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 142, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 22),
                _AuthOptionButton(
                  icon: Icons.login_rounded,
                  label: loginLabel,
                  primary: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push('/login');
                  },
                ),
                const SizedBox(height: 10),
                _AuthOptionButton(
                  icon: Icons.person_add_alt_1_rounded,
                  label: signupLabel,
                  primary: false,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push('/signup');
                  },
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                    child: Text(
                      closeHint,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: btn) : btn;
  }
}

class _AuthOptionButton extends StatelessWidget {
  const _AuthOptionButton({
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgGradient = primary
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, Color(0xFF152E69)],
          )
        : null;
    final fg = primary ? Colors.white : AppColors.primary;
    final bgFlat = primary ? null : AppColors.primaryLight.withValues(alpha: 0.28);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: bgFlat,
            gradient: bgGradient,
            borderRadius: BorderRadius.circular(16),
            border: primary
                ? null
                : Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    width: 1.2,
                  ),
            boxShadow: primary
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.32),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: primary
                        ? Colors.white.withValues(alpha: 0.18)
                        : AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: fg),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, size: 18, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
