import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../widgets/form_widgets.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reviewCtrl = TextEditingController();
  int _stars = 5;
  bool _submitting = false;

  static String _profileDisplayName(User user, AppLocalizations l10n) {
    final dn = user.displayName?.trim();
    if (dn != null && dn.isNotEmpty) return dn;
    final emailLocal = user.email?.split('@').first.trim();
    if (emailLocal != null && emailLocal.isNotEmpty) return emailLocal;
    return l10n.student;
  }

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;
    if (uid == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.feedbackLoginRequired)),
      );
      context.push('/login');
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await ContentRepository.instance.submitFeedbackSubmission(
        uid: uid,
        name: _profileDisplayName(user, l10n),
        stars: _stars,
        review: _reviewCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.feedbackThankYou)),
      );
      context.pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.feedbackSendError)),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final signedInAs = _profileDisplayName(user, l10n);

    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      appBar: AppBar(
        backgroundColor: AppColors.bgWhite,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          l10n.feedbackYourFeedback,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLarge,
          vertical: 16,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.feedbackTellUs,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary.withValues(alpha: 0.95),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.feedbackSharingAs(signedInAs),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                l10n.feedbackRating,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final n = i + 1;
                  final selected = n <= _stars;
                  return IconButton(
                    onPressed: () => setState(() => _stars = n),
                    icon: Icon(
                      selected ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 36,
                      color: selected
                          ? const Color(0xFFFFB800)
                          : const Color(0xFFBDBDBD),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _reviewCtrl,
                maxLines: 6,
                maxLength: 2000,
                decoration: InputDecoration(
                  hintText: l10n.feedbackReviewHint,
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: AppColors.bgLightGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.length < 10) {
                    return l10n.feedbackReviewMinLength;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: _submitting ? l10n.feedbackSending : l10n.feedbackSubmit,
                onPressed: _submitting ? () {} : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
