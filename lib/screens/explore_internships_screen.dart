import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../data/models/internship.dart';

class ExploreInternshipsScreen extends StatelessWidget {
  const ExploreInternshipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: StreamBuilder<List<Internship>>(
        stream: ContentRepository.instance.watchInternships(),
        builder: (context, snapshot) {
          final jobs = snapshot.data;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.paddingLarge,
                  AppDimensions.paddingMedium,
                  AppDimensions.paddingLarge,
                  8,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: AppColors.textPrimary,
                            ),
                            onPressed: () => context.pop(),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.exploreInternshipsTitle,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        snapshot.hasError
                            ? l10n.exploreInternshipsOffline
                            : l10n.exploreInternshipsSubtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.exploreInternshipsHero,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!snapshot.hasData && !snapshot.hasError)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (jobs != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.paddingLarge,
                    8,
                    AppDimensions.paddingLarge,
                    40,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final job = jobs[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: InkWell(
                            onTap: () =>
                                context.push('/internship/${job.id}'),
                            borderRadius: BorderRadius.circular(12),
                            child: _InternshipRow(job: job),
                          ),
                        );
                      },
                      childCount: jobs.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _InternshipRow extends StatelessWidget {
  const _InternshipRow({required this.job});

  final Internship job;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgLightGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(job.iconEmoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      job.company,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        job.duration,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
