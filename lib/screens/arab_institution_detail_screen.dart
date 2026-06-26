import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_colors.dart';
import '../data/explore_repository.dart';
import '../data/models/arab_institution.dart';
import '../data/models/review.dart';
import '../l10n/app_localizations.dart';
import '../widgets/qa_section.dart';
import '../widgets/reviews_section.dart';

class ArabInstitutionDetailScreen extends StatelessWidget {
  const ArabInstitutionDetailScreen({super.key, required this.institutionId});
  final String institutionId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<ArabInstitution?>(
      future: ExploreRepository.instance.getArabInstitution(institutionId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.universityTitle)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final inst = snapshot.data;
        if (inst == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.universityTitle)),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.institutionNotFound),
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
        return _InstitutionDetailView(inst: inst, l10n: l10n);
      },
    );
  }
}

class _InstitutionDetailView extends StatelessWidget {
  const _InstitutionDetailView({required this.inst, required this.l10n});
  final ArabInstitution inst;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final accent = inst.accentColor;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: CustomScrollView(
        slivers: [
          // ── Hero header ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: accent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _HeroHeader(inst: inst, accent: accent),
            ),
          ),

          // ── Content ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Key facts
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.about,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0D1B3E),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (inst.description.isNotEmpty)
                          Text(
                            inst.description,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.6,
                              color: Color(0xFF444C6B),
                            ),
                          ),
                        const SizedBox(height: 16),
                        _QuickFacts(inst: inst, accent: accent),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Faculties
                  if (inst.faculties.isNotEmpty) ...[
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.school_rounded,
                                  color: Color(0xFF1565C0), size: 18),
                              const SizedBox(width: 6),
                              Text(
                                l10n.facultiesColleges,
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
                            spacing: 8,
                            runSpacing: 8,
                            children: inst.faculties
                                .map((f) =>
                                    _FacultyChip(label: f, accent: accent))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Rankings / QS
                  if (inst.ranking != null) ...[
                    _SectionCard(
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text('⭐', style: TextStyle(fontSize: 22)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.internationalRanking,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0D1B3E),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  inst.ranking!,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF5C6785),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Q&A
                  QaSection(
                    targetType: ReviewTargetType.institution,
                    targetId: inst.id,
                    accentColor: AppColors.primary,
                  ),
                  const SizedBox(height: 14),

                  // Reviews
                  ReviewsSection(
                    targetType: ReviewTargetType.institution,
                    targetId: inst.id,
                    accentColor: accent,
                  ),
                  const SizedBox(height: 14),

                  // Website button
                  if (inst.website != null)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            launchUrl(
                              Uri.parse(inst.website ?? 'https://aast.edu'),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.language_rounded,
                                    color: Colors.white, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.visitOfficialWebsite,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Hero header
// ─────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.inst, required this.accent});
  final ArabInstitution inst;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Gradient background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent,
                Color.lerp(accent, Colors.black, 0.3)!,
              ],
            ),
          ),
        ),
        // Decorative circles
        Positioned(
          top: -30,
          right: -30,
          child: Container(
            width: 120,
            height: 120,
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
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
        ),
        // Content
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(inst.countryFlag,
                  style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text(
                inst.nameEn,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.2,
                  shadows: [
                    Shadow(color: Colors.black38, blurRadius: 4),
                  ],
                ),
              ),
              if (inst.nameAr != null) ...[
                const SizedBox(height: 4),
                Text(
                  inst.nameAr!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// Quick facts row
// ─────────────────────────────────────────────────────────

class _QuickFacts extends StatelessWidget {
  const _QuickFacts({required this.inst, required this.accent});
  final ArabInstitution inst;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final facts = <_Fact>[];
    if (inst.city != null) {
      facts.add(_Fact('📍', l10n.factLocation, inst.city!));
    }
    if (inst.founded != null) {
      facts.add(_Fact('📅', l10n.factFounded, '${inst.founded}'));
    }
    facts.add(_Fact('🏫', l10n.factType, inst.typeLabel));
    facts.add(_Fact('🌐', l10n.factCountry, inst.countryName));

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          facts.map((f) => _FactChip(fact: f, accent: accent)).toList(),
    );
  }
}

class _Fact {
  const _Fact(this.icon, this.key, this.value);
  final String icon;
  final String key;
  final String value;
}

class _FactChip extends StatelessWidget {
  const _FactChip({required this.fact, required this.accent});
  final _Fact fact;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(fact.icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                fact.key,
                style: const TextStyle(
                  fontSize: 9,
                  color: Color(0xFF8892A6),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                fact.value,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Faculty chip
// ─────────────────────────────────────────────────────────

class _FacultyChip extends StatelessWidget {
  const _FacultyChip({required this.label, required this.accent});
  final String label;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: accent,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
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
