import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../constants/app_colors.dart';
import '../data/recommendation_repository.dart';
import '../l10n/app_localizations.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({
    super.key,
    required this.uid,
    required this.answers,
  });

  final String uid;
  final Map<String, dynamic> answers;

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  late Future<List<RecommendationResult>> _future;

  @override
  void initState() {
    super.initState();
    _future = RecommendationRepository.getRecommendations(
      uid: widget.uid,
      answers: widget.answers,
    );
  }

  void _share(List<RecommendationResult> results, AppLocalizations l10n) {
    final buf = StringBuffer('${l10n.recommendationsShareIntro}\n\n');
    for (var i = 0; i < results.length; i++) {
      final r = results[i];
      buf.writeln(
        l10n.recommendationsShareLine(
          i + 1,
          r.collegeName,
          r.confidencePct,
        ),
      );
    }
    buf.writeln('\n${l10n.recommendationsShareFooter}');
    Share.share(buf.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: FutureBuilder<List<RecommendationResult>>(
        future: _future,
        builder: (context, snapshot) {
          return CustomScrollView(
            slivers: [
              _buildHeader(context, snapshot, l10n),
              if (snapshot.connectionState == ConnectionState.waiting)
                SliverFillRemaining(child: _LoadingView(l10n: l10n))
              else if (snapshot.hasError)
                SliverFillRemaining(
                  child: _ErrorView(
                    l10n: l10n,
                    error: snapshot.error.toString(),
                    onRetry: () => setState(() {
                      _future = RecommendationRepository.getRecommendations(
                        uid: widget.uid,
                        answers: widget.answers,
                      );
                    }),
                  ),
                )
              else
                _buildResults(context, snapshot.data ?? [], l10n),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AsyncSnapshot<List<RecommendationResult>> snapshot,
    AppLocalizations l10n,
  ) {
    final hasOffline =
        snapshot.data?.any((r) => r.isOffline) ?? false;

    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        onPressed: () => context.go('/home'),
      ),
      actions: [
        if (snapshot.hasData && (snapshot.data?.isNotEmpty ?? false))
          IconButton(
            icon: const Icon(Icons.share_rounded, color: Colors.white),
            tooltip: l10n.recommendationsShareTooltip,
            onPressed: () => _share(snapshot.data!, l10n),
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0D1B3E), Color(0xFF1E3A8A), Color(0xFF2563EB)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.recommendationsTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.recommendationsSubtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 14,
                    ),
                  ),
                  if (hasOffline) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3CD),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.recommendationsOfflineBanner,
                        style: const TextStyle(
                          color: Color(0xFF856404),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    List<RecommendationResult> results,
    AppLocalizations l10n,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          ...results.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _RecommendationCard(
                    rank: e.key + 1,
                    result: e.value,
                    l10n: l10n,
                    onExplore: () =>
                        context.push('/college/${e.value.collegeId}'),
                  ),
                ),
              ),
          const SizedBox(height: 8),
          _BottomActions(
            l10n: l10n,
            onRetakeSurvey: () => context.push('/survey'),
            onShare: results.isNotEmpty ? () => _share(results, l10n) : null,
          ),
        ]),
      ),
    );
  }
}

// ── Loading / Error ──────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 20),
          Text(
            l10n.recommendationsLoadingTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.recommendationsLoadingSubtitle,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.l10n,
    required this.error,
    required this.onRetry,
  });
  final AppLocalizations l10n;
  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 56, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              l10n.recommendationsLoadError,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.tryAgain),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Recommendation Card ──────────────────────────────────────────────────────

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.rank,
    required this.result,
    required this.l10n,
    required this.onExplore,
  });

  final int rank;
  final RecommendationResult result;
  final AppLocalizations l10n;
  final VoidCallback onExplore;

  String get _medal {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '${rank}th';
    }
  }

  Color get _accentColor {
    switch (rank) {
      case 1:
        return const Color(0xFFD4A017);
      case 2:
        return const Color(0xFF9E9E9E);
      default:
        return AppColors.primary;
    }
  }

  double get _cardElevation => rank == 1 ? 6 : 2;

  @override
  Widget build(BuildContext context) {
    final pct = (result.confidencePct.clamp(0, 100)) / 100;

    return Card(
      elevation: _cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: rank == 1
            ? BorderSide(
                color: _accentColor.withValues(alpha: 0.5),
                width: 1.5,
              )
            : BorderSide.none,
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _medal,
                  style: TextStyle(
                    fontSize: rank == 1 ? 28 : 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    result.collegeName,
                    style: TextStyle(
                      fontSize: rank == 1 ? 17 : 15,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0D1B3E),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE5EAF2),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(_accentColor),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.recommendationsConfidence(result.confidencePct),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              result.justification,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),
            if (result.topPrograms.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: result.topPrograms
                    .map(
                      (p) => Chip(
                        label: Text(
                          p,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.08),
                        labelStyle:
                            const TextStyle(color: AppColors.primary),
                        side: BorderSide.none,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 0,
                        ),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onExplore,
                icon: const Icon(Icons.school_rounded, size: 18),
                label: Text(l10n.recommendationsExploreCollege),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bottom Actions ───────────────────────────────────────────────────────────

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.l10n,
    required this.onRetakeSurvey,
    required this.onShare,
  });

  final AppLocalizations l10n;
  final VoidCallback onRetakeSurvey;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onRetakeSurvey,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(
              l10n.recommendationsRetake,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        if (onShare != null) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onShare,
              icon: const Icon(Icons.share_rounded),
              label: Text(
                l10n.recommendationsShare,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Shown when `/recommendations` is opened without survey [extra].
class RecommendationsGateScreen extends StatelessWidget {
  const RecommendationsGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recommendationsMissingDataTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.recommendationsMissingDataBody,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, height: 1.45),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.push('/survey'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.recommendationsGoSurvey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
