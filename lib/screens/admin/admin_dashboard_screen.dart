import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../constants/app_colors.dart';
import '../../data/models/question.dart';
import '../../data/models/review.dart';
import '../../data/question_repository.dart';
import '../../data/review_repository.dart';
import '../../data/user_role.dart';
import '../../l10n/app_localizations.dart';
import 'admin_career_data_tab.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _guardRole();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _guardRole() async {
    final role = await UserRoleService.instance.getRole();
    if (!mounted) return;
    if (!role.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/home');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          l10n.adminDashboardTitle,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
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
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: l10n.adminPendingReviews),
            Tab(text: l10n.adminPendingQuestions),
            Tab(text: l10n.adminCareerDataGaps),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _PendingReviewsTab(l10n: l10n),
          _PendingQuestionsTab(l10n: l10n),
          AdminCareerDataTab(l10n: l10n),
        ],
      ),
    );
  }
}

class _PendingReviewsTab extends StatelessWidget {
  const _PendingReviewsTab({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Review>>(
      stream: ReviewRepository.instance.watchPendingReviews(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reviews = snap.data ?? [];
        if (reviews.isEmpty) {
          return Center(
            child: Text(
              l10n.adminNoPendingReviews,
              style: const TextStyle(color: Color(0xFF888888)),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          itemBuilder: (context, i) => _PendingReviewCard(review: reviews[i]),
        );
      },
    );
  }
}

class _PendingQuestionsTab extends StatelessWidget {
  const _PendingQuestionsTab({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<EntityQuestion>>(
      stream: QuestionRepository.instance.watchPendingQuestions(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return Center(
            child: Text(
              l10n.adminNoPendingQuestions,
              style: const TextStyle(color: Color(0xFF888888)),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, i) =>
              _PendingQuestionCard(question: items[i], l10n: l10n),
        );
      },
    );
  }
}

class _PendingQuestionCard extends StatefulWidget {
  const _PendingQuestionCard({required this.question, required this.l10n});
  final EntityQuestion question;
  final AppLocalizations l10n;

  @override
  State<_PendingQuestionCard> createState() => _PendingQuestionCardState();
}

class _PendingQuestionCardState extends State<_PendingQuestionCard> {
  bool _loading = false;

  Future<void> _answer() async {
    final ctrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.l10n.adminAnswerQuestion),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: widget.l10n.adminYourAnswer,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(widget.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(widget.l10n.adminSubmitAnswer),
          ),
        ],
      ),
    );
    if (confirmed != true || ctrl.text.trim().length < 5) return;

    setState(() => _loading = true);
    try {
      await QuestionRepository.instance.answerQuestion(
        widget.question.id,
        answer: ctrl.text.trim(),
        answeredBy: 'Admin',
        askerUid: widget.question.uid,
        targetLabel: widget.question.targetId,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not submit answer.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.targetId,
            style: const TextStyle(fontSize: 11, color: Color(0xFF888888)),
          ),
          const SizedBox(height: 6),
          Text(
            q.userName,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(q.question, style: const TextStyle(fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else
            FilledButton(
              onPressed: _answer,
              child: Text(widget.l10n.adminSubmitAnswer),
            ),
        ],
      ),
    );
  }
}

class _PendingReviewCard extends StatefulWidget {
  const _PendingReviewCard({required this.review});
  final Review review;

  @override
  State<_PendingReviewCard> createState() => _PendingReviewCardState();
}

class _PendingReviewCardState extends State<_PendingReviewCard> {
  bool _loading = false;

  Future<void> _approve() async {
    setState(() => _loading = true);
    try {
      await ReviewRepository.instance.approveReview(
        widget.review.id,
        targetType: widget.review.targetType,
        targetId: widget.review.targetId,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not approve review.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _reject() async {
    final reasonCtrl = TextEditingController();
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.adminRejectReview),
        content: TextField(
          controller: reasonCtrl,
          decoration: InputDecoration(
            labelText: l10n.adminRejectReason,
            border: const OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.adminReject),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _loading = true);
    try {
      await ReviewRepository.instance.rejectReview(
        widget.review.id,
        reason: reasonCtrl.text.trim(),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not reject review.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final review = widget.review;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            review.userName,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(review.text, style: const TextStyle(fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reject,
                    child: Text(l10n.adminReject),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _approve,
                    child: Text(l10n.adminApprove),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
