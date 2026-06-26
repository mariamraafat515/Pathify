import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../data/models/question.dart';
import '../data/models/review.dart';
import '../data/question_repository.dart';
import '../l10n/app_localizations.dart';
import '../utils/profanity_filter.dart';

class QaSection extends StatelessWidget {
  const QaSection({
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

    return StreamBuilder<List<EntityQuestion>>(
      stream: QuestionRepository.instance.watchAnsweredQuestions(
        targetType.value,
        targetId,
      ),
      builder: (context, snap) {
        final items = snap.data ?? [];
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
              Text(
                l10n.qaTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0D1B3E),
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                Text(
                  l10n.qaEmpty,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF888888)),
                )
              else
                ...items.take(5).map((q) => _QaCard(question: q)),
              const SizedBox(height: 12),
              _AskButton(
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

class _QaCard extends StatelessWidget {
  const _QaCard({required this.question});
  final EntityQuestion question;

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
          Text(
            'Q: ${question.question}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D1B3E),
            ),
          ),
          if (question.answer != null) ...[
            const SizedBox(height: 6),
            Text(
              'A: ${question.answer}',
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF444C6B),
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AskButton extends StatelessWidget {
  const _AskButton({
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
        label: Text(l10n.qaSignInToAsk),
        onPressed: () => context.push('/login'),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: Icon(Icons.help_outline, size: 16, color: accent),
        label: Text(l10n.qaAskQuestion, style: TextStyle(color: accent)),
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => _AskSheet(
            uid: uid,
            targetType: targetType,
            targetId: targetId,
            accent: accent,
          ),
        ),
      ),
    );
  }
}

class _AskSheet extends StatefulWidget {
  const _AskSheet({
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
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  final _ctrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final text = _ctrl.text.trim();
    if (text.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.qaMinLength)),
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
      final userName = userDoc.data()?['fullName'] as String? ?? 'Student';

      await QuestionRepository.instance.submitQuestion(EntityQuestion(
        id: '',
        targetType: widget.targetType.value,
        targetId: widget.targetId,
        uid: widget.uid,
        userName: userName,
        question: text,
        status: QuestionStatus.pending,
        createdAt: DateTime.now(),
      ));

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.qaSubmittedPending)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.qaSubmitError)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
          Text(
            l10n.qaAskQuestion,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D1B3E),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: l10n.qaYourQuestion,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submitting ? null : () => _submit(l10n),
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.qaSubmit),
            ),
          ),
        ],
      ),
    );
  }
}
