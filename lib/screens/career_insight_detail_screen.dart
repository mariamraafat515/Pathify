import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../constants/app_colors.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../data/models/career_insight.dart';

class CareerInsightDetailScreen extends StatelessWidget {
  const CareerInsightDetailScreen({super.key, required this.insightId});

  final String insightId;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CareerInsight?>(
      future: ContentRepository.instance.getCareerInsight(insightId),
      builder: (context, snap) {
        final l10n = AppLocalizations.of(context)!;
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final insight = snap.data;
        if (insight == null) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            body: Center(child: Text(l10n.insightNotFound)),
          );
        }
        return _InsightDetailBody(insight: insight);
      },
    );
  }
}

class _InsightDetailBody extends StatelessWidget {
  const _InsightDetailBody({required this.insight});

  final CareerInsight insight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bodyText = insight.body.isNotEmpty
        ? insight.body
        : l10n.insightNoContent;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E3A8A), Color(0xFF2D55C0)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 40,
                      bottom: -20,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.04),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Text(
                            insight.iconEmoji,
                            style: const TextStyle(fontSize: 64),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              titlePadding: const EdgeInsets.fromLTRB(56, 0, 16, 14),
              title: Text(
                insight.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  insight.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D1B3E),
                    height: 1.2,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 16,
                      color: Color(0xFF888888),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      insight.author,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF555555),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.remove_red_eye_outlined,
                      size: 15,
                      color: Color(0xFF888888),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      insight.viewsLabel,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF888888),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  height: 1,
                  color: const Color(0xFFEEEEEE),
                ),
                const SizedBox(height: 20),
                Text(
                  bodyText,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.65,
                    color: Color(0xFF555555),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ShareBar(insight: insight, l10n: l10n),
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.insight, required this.l10n});

  final CareerInsight insight;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
        child: ElevatedButton.icon(
          onPressed: () {
            final excerpt = insight.body.isNotEmpty
                ? insight.body.substring(
                    0,
                    insight.body.length > 200 ? 200 : insight.body.length,
                  )
                : '';
            final text =
                '${insight.title}\nBy ${insight.author} · ${insight.viewsLabel}\n\n$excerpt\n\n${l10n.insightShareVia}';
            Share.share(text);
          },
          icon: const Icon(Icons.share_rounded, size: 20),
          label: Text(
            l10n.insightShareThis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}
