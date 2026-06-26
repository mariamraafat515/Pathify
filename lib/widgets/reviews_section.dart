import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../data/models/review.dart';
import '../data/review_repository.dart';
import '../l10n/app_localizations.dart';
import '../utils/profanity_filter.dart';

class ReviewsSection extends StatelessWidget {
  const ReviewsSection({
    super.key,
    required this.targetType,
    required this.targetId,
    this.accentColor,
  });

  final ReviewTargetType targetType;
  final String targetId;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = accentColor ?? AppColors.primary;

    return StreamBuilder<List<Review>>(
      stream: ReviewRepository.instance.watchApprovedReviews(
        targetType,
        targetId,
      ),
      builder: (context, snap) {
        final reviews = snap.data ?? [];
        final avgRating = reviews.isEmpty
            ? 0.0
            : reviews.fold<int>(0, (acc, r) => acc + r.stars) /
                reviews.length;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l10n.reviewsTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0D1B3E),
                    ),
                  ),
                  const Spacer(),
                  if (reviews.isNotEmpty) ...[
                    Icon(Icons.star_rounded,
                        color: Colors.amber.shade600, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0D1B3E),
                      ),
                    ),
                    Text(
                      ' (${reviews.length})',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF888888)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              if (reviews.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l10n.reviewsEmpty,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF888888)),
                  ),
                )
              else
                ...reviews.take(3).map((r) => _ReviewCard(review: r)),
              const SizedBox(height: 12),
              _WriteReviewButton(
                targetType: targetType,
                targetId: targetId,
                accent: accent,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.userName.isNotEmpty ? review.userName : 'Student',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D1B3E),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _StarRow(stars: review.stars),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            review.text,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF444C6B),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
          color: Colors.amber.shade600,
          size: 13,
        ),
      ),
    );
  }
}

class _WriteReviewButton extends StatelessWidget {
  const _WriteReviewButton({
    required this.targetType,
    required this.targetId,
    required this.accent,
  });

  final ReviewTargetType targetType;
  final String targetId;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return OutlinedButton.icon(
        icon: const Icon(Icons.lock_outline, size: 16),
        label: Text(l10n.reviewsSignInToReview),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () => context.push('/login'),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: Icon(Icons.rate_review_outlined, size: 16, color: accent),
        label: Text(
          l10n.reviewsWriteReview,
          style:
              TextStyle(color: accent, fontWeight: FontWeight.w700),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: accent),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(vertical: 10),
        ),
        onPressed: () => _showReviewDialog(context, uid, l10n, accent),
      ),
    );
  }

  Future<void> _showReviewDialog(
    BuildContext context,
    String uid,
    AppLocalizations l10n,
    Color accent,
  ) async {
    final alreadyReviewed = await ReviewRepository.instance
        .hasUserReviewed(uid, targetType, targetId);
    if (!context.mounted) return;

    if (alreadyReviewed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reviewsAlreadyReviewed)),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _WriteReviewSheet(
        uid: uid,
        targetType: targetType,
        targetId: targetId,
        accent: accent,
      ),
    );
  }
}

class _WriteReviewSheet extends StatefulWidget {
  const _WriteReviewSheet({
    required this.uid,
    required this.targetType,
    required this.targetId,
    required this.accent,
  });

  final String uid;
  final ReviewTargetType targetType;
  final String targetId;
  final Color accent;

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  final _textCtrl = TextEditingController();
  int _stars = 4;
  bool _submitting = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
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
            l10n.reviewsWriteReview,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D1B3E),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.reviewsRating,
            style: const TextStyle(
                fontSize: 13, color: Color(0xFF444C6B)),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              5,
              (i) => GestureDetector(
                onTap: () => setState(() => _stars = i + 1),
                child: Icon(
                  i < _stars
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: Colors.amber.shade600,
                  size: 36,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _textCtrl,
            maxLines: 4,
            maxLength: 1000,
            decoration: InputDecoration(
              labelText: l10n.reviewsYourReview,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    BorderSide(color: widget.accent, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: widget.accent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed:
                  _submitting ? null : () => _submit(context, l10n),
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      l10n.reviewsSubmit,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, AppLocalizations l10n) async {
    final text = _textCtrl.text.trim();
    if (text.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reviewsMinLength)),
      );
      return;
    }
    if (ProfanityFilter.containsProfanity(text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reviewsProfanity)),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .get();
      final userName = userDoc.data()?['fullName'] as String? ??
          FirebaseAuth.instance.currentUser?.displayName ??
          'Student';

      await ReviewRepository.instance.submitReview(Review(
        id: '',
        targetType: widget.targetType,
        targetId: widget.targetId,
        uid: widget.uid,
        userName: userName,
        stars: _stars,
        text: text,
        status: ReviewStatus.pending,
        createdAt: DateTime.now(),
      ));

      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reviewsSubmittedPending)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reviewsSubmitError)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
