import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../l10n/app_localizations.dart';
import '../widgets/blob_header.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const String _logoAsset = 'assets/images/logo.png';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, child: BlobHeader()),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Image.asset(
                _logoAsset,
                width: MediaQuery.sizeOf(context).width * 0.88,
                fit: BoxFit.contain,
                // Keep original PNG alpha exactly as exported.
                filterQuality: FilterQuality.none,
                isAntiAlias: true,
              ),
            ),
          ),

          Positioned(
            bottom: 50,
            left: AppDimensions.paddingXLarge,
            right: AppDimensions.paddingXLarge,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: AppDimensions.buttonHeight,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.push('/onboarding'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.bgWhite,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusXLarge),
                      ),
                    ),
                    child: Text(
                      l10n.letsGetStarted,
                      style: const TextStyle(
                        fontSize: AppDimensions.textButton,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text.rich(
                  textAlign: TextAlign.center,
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      TextSpan(text: l10n.welcomeHaveAccountPrefix),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: () => context.push('/login'),
                          child: Text(
                            l10n.welcomeLogInLink,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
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
