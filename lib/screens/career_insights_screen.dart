import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../data/career_program_catalog_repository.dart';
import '../data/local_career_demand.dart';
import '../data/content_repository.dart';
import '../data/local_explore_data.dart';
import '../l10n/app_localizations.dart';
import '../data/models/career_insight.dart';
import 'program_detail_screen.dart';

class CareerInsightsScreen extends StatefulWidget {
  const CareerInsightsScreen({super.key});

  @override
  State<CareerInsightsScreen> createState() => _CareerInsightsScreenState();
}

class _CareerInsightsScreenState extends State<CareerInsightsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _demandFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: SafeArea(
        bottom: false,
        child: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.paddingLarge,
              AppDimensions.paddingMedium,
              AppDimensions.paddingLarge,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    l10n.careerInsightsTitle,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.careerBrowseSubtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TabBar(
                    controller: _tabs,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicatorColor: AppColors.primary,
                    tabs: [
                      Tab(text: l10n.careerLaborMarketTab),
                      Tab(text: l10n.careerGuidesTab),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _LaborMarketTab(
              demandFilter: _demandFilter,
              onDemandFilterChanged: (v) => setState(() => _demandFilter = v),
            ),
            const _GuidesTab(),
          ],
        ),
        ),
      ),
    );
  }
}

class _LaborMarketTab extends StatelessWidget {
  const _LaborMarketTab({
    required this.demandFilter,
    required this.onDemandFilterChanged,
  });

  final String demandFilter;
  final ValueChanged<String> onDemandFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filter = demandFilter == 'all' ? null : demandFilter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              _FilterChip(
                label: l10n.careerFilterAll,
                selected: demandFilter == 'all',
                onTap: () => onDemandFilterChanged('all'),
              ),
              _FilterChip(
                label: l10n.demandHigh,
                selected: demandFilter == 'high',
                onTap: () => onDemandFilterChanged('high'),
              ),
              _FilterChip(
                label: l10n.demandMedium,
                selected: demandFilter == 'medium',
                onTap: () => onDemandFilterChanged('medium'),
              ),
              _FilterChip(
                label: l10n.demandLow,
                selected: demandFilter == 'low',
                onTap: () => onDemandFilterChanged('low'),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<CareerProgramListing>>(
            stream: CareerProgramCatalogRepository.instance
                .watchPrograms(demandLevel: filter),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _LocalLaborMarketList(demandFilter: demandFilter);
              }
              final programs = snapshot.data ?? [];
              if (programs.isEmpty) {
                return _LocalLaborMarketList(demandFilter: demandFilter);
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                itemCount: programs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) =>
                    _ProgramListingCard(listing: programs[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LocalLaborMarketList extends StatelessWidget {
  const _LocalLaborMarketList({required this.demandFilter});

  final String demandFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final listings = CareerProgramCatalogRepository.localBachelorListings();

    final filtered = demandFilter == 'all'
        ? listings
        : listings
            .where(
              (l) =>
                  (l.demandLevel ?? LocalCareerDemand.demandLevelFor(
                        l.collegeId,
                        l.programId,
                      ))
                      .toLowerCase() ==
                  demandFilter.toLowerCase(),
            )
            .toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            demandFilter == 'all'
                ? l10n.careerDataUnavailable
                : l10n.careerNoProgramsForFilter,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _ProgramListingCard(listing: filtered[i]),
    );
  }
}

class _ProgramListingCard extends StatelessWidget {
  const _ProgramListingCard({required this.listing});

  final CareerProgramListing listing;

  Color _demandColor(String? level) {
    switch (level) {
      case 'high':
        return const Color(0xFF2E7D32);
      case 'low':
        return const Color(0xFF757575);
      default:
        return const Color(0xFFF57C00);
    }
  }

  String _demandLabel(String? level, AppLocalizations l10n) {
    switch (level) {
      case 'high':
        return l10n.demandHigh;
      case 'low':
        return l10n.demandLow;
      default:
        return l10n.demandMedium;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isAr = locale == 'ar';
    final college = LocalExploreData.collegeById(listing.collegeId);
    final accent =
        college != null ? Color(college.accentArgb) : AppColors.primary;

    final hasSalary = listing.entrySalaryMin != null &&
        listing.entrySalaryMax != null;
    final salaryText = hasSalary
        ? '${listing.entrySalaryMin} - ${listing.entrySalaryMax} EGP/mo'
        : l10n.financialEstimateUnavailable;

    return InkWell(
      onTap: () => openProgramDetail(
        context,
        collegeId: listing.collegeId,
        programId: listing.programId,
      ),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgLightGrey,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAr ? listing.programNameAr : listing.programNameEn,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              isAr ? listing.collegeNameAr : listing.collegeNameEn,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (listing.demandLevel != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _demandColor(listing.demandLevel)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _demandLabel(listing.demandLevel, l10n),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _demandColor(listing.demandLevel),
                      ),
                    ),
                  ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: AppColors.textHint,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              salaryText,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary.withValues(alpha: 0.15),
        checkmarkColor: AppColors.primary,
      ),
    );
  }
}

class _GuidesTab extends StatelessWidget {
  const _GuidesTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<CareerInsight>>(
      stream: ContentRepository.instance.watchCareerInsights(),
      builder: (context, snapshot) {
        final insights = snapshot.data;
        if (!snapshot.hasData && !snapshot.hasError) {
          return const Center(child: CircularProgressIndicator());
        }
        if (insights == null || insights.isEmpty) {
          return Center(child: Text(l10n.offlineContent));
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          itemCount: insights.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _GuideCard(insight: insights[i]),
        );
      },
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.insight});

  final CareerInsight insight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/career-insight/${insight.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgLightGrey,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(insight.iconEmoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    insight.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.textHint,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    insight.author,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    insight.viewsLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



