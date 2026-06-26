import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/index.dart';
import '../data/explore_repository.dart';
import '../data/models/college_detail.dart';
import '../data/financial_estimate.dart';
import '../data/models/review.dart';
import '../l10n/app_localizations.dart';
import '../widgets/financial_estimate_card.dart';
import '../screens/program_detail_screen.dart';
import '../widgets/qa_section.dart';
import '../widgets/reviews_section.dart';

class CollegeDetailScreen extends StatelessWidget {
  const CollegeDetailScreen({super.key, required this.collegeId});
  final String collegeId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<CollegeDetail?>(
      future: ExploreRepository.instance.getAastmtCollege(collegeId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.collegeTitle)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final college = snapshot.data;
        if (college == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.collegeTitle)),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.collegeNotFound),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(l10n.goBack),
                  ),
                ],
              ),
            ),
          );
        }
        return _CollegeDetailView(college: college, l10n: l10n);
      },
    );
  }
}

class _CollegeDetailView extends StatelessWidget {
  const _CollegeDetailView({required this.college, required this.l10n});
  final CollegeDetail college;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final accent = college.accentColor;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: CustomScrollView(
        slivers: [
          // ── Hero header ───────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 230,
            pinned: true,
            backgroundColor: accent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _HeroHeader(college: college, accent: accent),
            ),
          ),

          // ── Scrollable content ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // About Program card
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aboutProgram,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0D1B3E),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          college.description,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.6,
                            color: Color(0xFF444C6B),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Stats row
                        _StatsRow(college: college),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Accreditations
                  if (college.accreditations.isNotEmpty) ...[
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.verified_rounded,
                                  color: Color(0xFF1565C0), size: 18),
                              const SizedBox(width: 6),
                              Text(
                                l10n.accreditations,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0D1B3E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: college.accreditations
                                .map((a) => _AccreditBadge(label: a))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Programs section
                  if (college.programs.isNotEmpty) ...[
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.programs,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0D1B3E),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _showAllPrograms(context, college, accent),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: accent.withValues(alpha: 0.35)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        l10n.seeAll,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.arrow_forward_rounded,
                                          size: 13, color: accent),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: college.programs
                                .take(8)
                                .map((p) => GestureDetector(
                                      onTap: () => openProgramDetail(
                                        context,
                                        collegeId: college.id,
                                        programId: p.id,
                                      ),
                                      child: _ProgramChip(
                                        program: p,
                                        accentColor: accent,
                                      ),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Campuses
                  if (college.campuses.isNotEmpty) ...[
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded,
                                  color: Color(0xFF1565C0), size: 18),
                              const SizedBox(width: 6),
                              Text(
                                l10n.campuses,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0D1B3E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ...college.campuses.map(
                            (c) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: accent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    c,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF444C6B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Future Jobs
                  if (college.futureJobs.isNotEmpty) ...[
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.futureJobs,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0D1B3E),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _showAllJobs(context, college, accent),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: accent.withValues(alpha: 0.35)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        l10n.seeAll,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.arrow_forward_rounded,
                                          size: 13, color: accent),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 122,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: college.futureJobs.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, i) =>
                                  _FutureJobCard(
                                job: college.futureJobs[i],
                                accent: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  const SizedBox(height: 14),
                  FinancialEstimateCard(
                    estimate: FinancialEstimate.forCollege(college),
                    accentColor: accent,
                  ),
                  const SizedBox(height: 14),
                  QaSection(
                    targetType: ReviewTargetType.college,
                    targetId: college.id,
                    accentColor: accent,
                  ),
                  const SizedBox(height: 14),

                  // Reviews
                  ReviewsSection(
                    targetType: ReviewTargetType.college,
                    targetId: college.id,
                    accentColor: accent,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom action buttons ──────────────────────────────────────
      bottomNavigationBar: _BottomActions(college: college, accent: accent),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Hero header widget
// ─────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.college, required this.accent});
  final CollegeDetail college;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background image or gradient
        if (college.imageAsset != null &&
            college.imageAsset != 'assets/images/logo.png')
          Image.asset(
            college.imageAsset!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _GradBg(accent: accent),
          )
        else
          _GradBg(accent: accent),

        // Overlay for readability
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                accent.withValues(alpha: 0.15),
                accent.withValues(alpha: 0.82),
              ],
            ),
          ),
        ),

        // Decorative circles
        Positioned(
          top: -30,
          right: -30,
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          left: -20,
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
        ),

        // Content
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Emoji bubble
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Center(
                    child: Text(
                      college.emojiIcon,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        college.nameEn,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.2,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      if (college.deanName != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          college.deanName!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        '${_fmt(college.studentsEstimate)} ${AppLocalizations.of(context)!.studentsSuffix}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)},000';
    return '$n';
  }
}

class _GradBg extends StatelessWidget {
  const _GradBg({required this.accent});
  final Color accent;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent,
            Color.lerp(accent, Colors.black, 0.35)!,
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Stats row
// ─────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.college});
  final CollegeDetail college;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _StatCell(
            value: '${college.programsCount}',
            label: l10n.statPrograms,
          ),
          _Divider(),
          _StatCell(
            value: _fmtStat(college.studentsEstimate),
            label: l10n.statStudents,
          ),
          _Divider(),
          _StatCell(
            value: '${college.employmentRate}%',
            label: l10n.statEmployment,
          ),
        ],
      ),
    );
  }

  String _fmtStat(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)},000';
    return '$n';
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D1B3E),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFF5C6785),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: const Color(0xFFD0D5E8),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Program chip
// ─────────────────────────────────────────────────────────

class _ProgramChip extends StatelessWidget {
  const _ProgramChip({required this.program, required this.accentColor});
  final CollegeProgram program;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    Color chipColor;
    switch (program.level) {
      case 'master':
        chipColor = const Color(0xFF6A1B9A);
        break;
      case 'phd':
        chipColor = const Color(0xFF1B5E20);
        break;
      default:
        chipColor = accentColor;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: chipColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (program.abetAccredited)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(Icons.verified_rounded,
                  size: 11, color: chipColor),
            ),
          Text(
            program.nameEn,
            style: TextStyle(
              color: chipColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Future job card
// ─────────────────────────────────────────────────────────

class _FutureJobCard extends StatelessWidget {
  const _FutureJobCard({required this.job, required this.accent});
  final FutureJob job;
  final Color accent;

  String _iconFor(String title) {
    final t = title.toLowerCase();
    if (t.contains('engineer') || t.contains('eng')) return '⚙️';
    if (t.contains('software') || t.contains('developer')) return '🖥️';
    if (t.contains('data') || t.contains('analyst')) return '📊';
    if (t.contains('doctor') || t.contains('physician')) return '🩺';
    if (t.contains('dental') || t.contains('dentist')) return '🦷';
    if (t.contains('pharma')) return '💊';
    if (t.contains('lawyer') || t.contains('law')) return '⚖️';
    if (t.contains('marine') || t.contains('maritime') || t.contains('martine')) return '🚢';
    if (t.contains('ai') || t.contains('robot') || t.contains('ml')) return '🤖';
    if (t.contains('supply') || t.contains('logistic')) return '📦';
    if (t.contains('business') || t.contains('financial')) return '📈';
    if (t.contains('captain') || t.contains('deck') || t.contains('officer')) return '⚓';
    if (t.contains('cyber') || t.contains('security')) return '🔐';
    if (t.contains('architect') || t.contains('civil')) return '🏗️';
    return '💼';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E9F4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_iconFor(job.title), style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              job.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D1B3E),
                height: 1.25,
              ),
            ),
          ),
          if (job.salaryRange != null) ...[
            const SizedBox(height: 2),
            Text(
              job.salaryRange!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ],
          if (job.growthPercent != null)
            Text(
              '+${job.growthPercent!.replaceAll('+', '')}',
              maxLines: 1,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2E7D32),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Accreditation badge
// ─────────────────────────────────────────────────────────

class _AccreditBadge extends StatelessWidget {
  const _AccreditBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF90CAF9)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1565C0),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Section card wrapper
// ─────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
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
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────
// Bottom action buttons
// ─────────────────────────────────────────────────────────

class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.college, required this.accent});
  final CollegeDetail college;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => context.push('/compare'),
              child: Text(
                l10n.compare,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => launchUrl(
                Uri.parse(college.website ?? 'https://aast.edu'),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(
                l10n.applyNow,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Bottom-sheet helpers (top-level)
// ─────────────────────────────────────────────────────────

void _showAllPrograms(
    BuildContext context, CollegeDetail college, Color accent) {
  final l10n = AppLocalizations.of(context)!;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (_, ctrl) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              l10n.allProgramsTitle(college.nameEn),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D1B3E),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: college.programs.length,
              itemBuilder: (_, i) {
                final p = college.programs[i];
                Color levelColor;
                String levelLabel;
                switch (p.level) {
                  case 'master':
                    levelColor = const Color(0xFF6A1B9A);
                    levelLabel = l10n.programLevelMaster;
                    break;
                  case 'phd':
                    levelColor = const Color(0xFF1B5E20);
                    levelLabel = l10n.programLevelPhd;
                    break;
                  case 'professional':
                    levelColor = const Color(0xFFBF360C);
                    levelLabel = l10n.programLevelProfessional;
                    break;
                  default:
                    levelColor = accent;
                    levelLabel = l10n.programLevelBachelor;
                }
                return GestureDetector(
                  onTap: () => openProgramDetail(
                    context,
                    collegeId: college.id,
                    programId: p.id,
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5E9F4)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.nameEn,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0D1B3E),
                                ),
                              ),
                              if (p.nameAr != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  p.nameAr!,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF5C6785),
                                  ),
                                ),
                              ],
                              if (p.durationYears != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  l10n.yearsCount(p.durationYears!),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF8892A6),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: levelColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: levelColor.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            levelLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: levelColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right_rounded,
                            size: 16, color: Colors.grey.shade400),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

void _showAllJobs(
    BuildContext context, CollegeDetail college, Color accent) {
  final l10n = AppLocalizations.of(context)!;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      maxChildSize: 0.88,
      builder: (_, ctrl) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              l10n.futureJobsTitle(college.nameEn),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D1B3E),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: college.futureJobs.length,
              itemBuilder: (_, i) {
                final job = college.futureJobs[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5E9F4)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          job.title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0D1B3E),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (job.salaryRange != null)
                            Text(
                              job.salaryRange!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                          if (job.growthPercent != null)
                            Text(
                              l10n.growthLabel(
                                job.growthPercent!.replaceAll('+', ''),
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
