import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../data/explore_repository.dart';
import '../l10n/app_localizations.dart';
import '../data/models/arab_institution.dart';
import '../data/models/college_detail.dart';
import '../widgets/blob_header.dart';

class ExploreUniversitiesScreen extends StatefulWidget {
  const ExploreUniversitiesScreen({super.key});

  @override
  State<ExploreUniversitiesScreen> createState() =>
      _ExploreUniversitiesScreenState();
}

class _ExploreUniversitiesScreenState extends State<ExploreUniversitiesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  String? _selectedCountry;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _maybePopOrHome(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: Column(
        children: [
          // ── Fixed header: blob + title + tabs ──────────────────────
          _ExploreHeader(
            tabController: _tab,
            onBack: () => _maybePopOrHome(context),
          ),
          // ── Scrollable tab content (fills rest of screen) ───────────
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _AastmtTab(),
                _ArabUniversitiesTab(
                  selectedCountry: _selectedCountry,
                  onCountryChanged: (c) => setState(() => _selectedCountry = c),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────

class _ExploreHeader extends StatelessWidget {
  const _ExploreHeader({
    required this.tabController,
    required this.onBack,
  });

  final TabController tabController;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final topPad = MediaQuery.of(context).padding.top;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Blob wave — compact but fully visible
        Stack(
          children: [
            const BlobHeader(heightFactor: 0.15),
            Positioned(
              top: topPad + 10,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onBack,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.exploreUniversitiesTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        // Subtitle + tabs
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.travel_explore_rounded,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.exploreUniversitiesSubtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF5C6785),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _TabBar(controller: tabController),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE8EAF0)),
      ],
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: controller,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: const Color(0xFF5C6785),
        labelStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(text: AppLocalizations.of(context)!.exploreTabAastmt),
          Tab(text: AppLocalizations.of(context)!.exploreTabArabUniversities),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Tab 1 – AASTMT Colleges (local data)
// ─────────────────────────────────────────────────────────

class _AastmtTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<CollegeDetail>>(
      stream: ExploreRepository.instance.watchAastmtColleges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return _EmptyState(
            icon: '🏛️',
            message: l10n.exploreNoColleges,
          );
        }
        return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: list.length,
      itemBuilder: (context, i) => _CollegeCard(
        college: list[i],
        onTap: () => context.push('/college/${list[i].id}'),
      ),
    );
      },
    );
  }
}

class _CollegeCard extends StatelessWidget {
  const _CollegeCard({required this.college, required this.onTap});
  final CollegeDetail college;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = college.accentColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo / gradient cover
              Expanded(
                flex: 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Real photo if available, else gradient
                    if (college.imageAsset != null &&
                        college.imageAsset != 'assets/images/logo.png')
                      Image.asset(
                        college.imageAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _GradientBox(accent: accent),
                      )
                    else
                      _GradientBox(accent: accent),
                    // Dark scrim so text stays readable
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.08),
                            Colors.black.withValues(alpha: 0.55),
                          ],
                        ),
                      ),
                    ),
                    // Emoji badge — bottom-left
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            college.emojiIcon,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    ),
                    // Student count badge — top-right
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_formatCount(college.studentsEstimate)} students',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Info section
              Expanded(
                flex: 4,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        college.nameEn,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0D1B3E),
                          height: 1.3,
                        ),
                      ),
                      if (college.deanName != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          college.deanName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: Color(0xFF5C6785),
                          ),
                        ),
                      ],
                      const Spacer(),
                      Row(
                        children: [
                          _StatPill(
                            label: '${college.programsCount} prog.',
                            color: accent,
                          ),
                          const SizedBox(width: 4),
                          _StatPill(
                            label: '${college.employmentRate}%',
                            color: const Color(0xFF2E7D32),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}k+';
    return '$n+';
  }
}

class _GradientBox extends StatelessWidget {
  const _GradientBox({required this.accent});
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
            Color.lerp(accent, Colors.black, 0.3)!,
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Tab 2 – Arab Universities (local data)
// ─────────────────────────────────────────────────────────

class _ArabUniversitiesTab extends StatelessWidget {
  const _ArabUniversitiesTab({
    required this.selectedCountry,
    required this.onCountryChanged,
  });
  final String? selectedCountry;
  final ValueChanged<String?> onCountryChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<List<Map<String, String>>>(
      future: ExploreRepository.instance.getArabCountries(),
      builder: (context, countriesSnap) {
        final countries = countriesSnap.data ?? [];
        return StreamBuilder<List<ArabInstitution>>(
          stream: ExploreRepository.instance.watchArabInstitutions(
            countryId: selectedCountry,
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snapshot.data ?? [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (countries.isNotEmpty)
                  _CountryFilterRow(
                    countries: countries,
                    selected: selectedCountry,
                    onSelected: onCountryChanged,
                  ),
                Expanded(
                  child: list.isEmpty
                      ? _EmptyState(
                          icon: '🌍',
                          message: l10n.exploreNoInstitutionsForCountry,
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 100),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: list.length,
                          itemBuilder: (context, i) => _InstitutionCard(
                            institution: list[i],
                            onTap: () => context.push(
                              '/arab-institution/${list[i].id}',
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _CountryFilterRow extends StatelessWidget {
  const _CountryFilterRow({
    required this.countries,
    required this.selected,
    required this.onSelected,
  });
  final List<Map<String, String>> countries;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        scrollDirection: Axis.horizontal,
        children: [
          _FilterChip(
            label: '🌍 All',
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          const SizedBox(width: 6),
          ...countries.map((c) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: _FilterChip(
                  label: '${c['flag']} ${c['name']}',
                  selected: selected == c['id'],
                  onTap: () => onSelected(c['id']),
                ),
              )),
        ],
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFD0D5E8),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 6,
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF5C6785),
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _InstitutionCard extends StatelessWidget {
  const _InstitutionCard({required this.institution, required this.onTap});
  final ArabInstitution institution;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = institution.accentColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Gradient header
              Expanded(
                flex: 4,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accent,
                            Color.lerp(accent, Colors.black, 0.28)!,
                          ],
                        ),
                      ),
                    ),
                    // Flag + type badge
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            institution.countryFlag,
                            style: const TextStyle(fontSize: 22),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              institution.typeLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Info section
              Expanded(
                flex: 5,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        institution.nameEn,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0D1B3E),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${institution.city ?? ''}, ${institution.countryName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: Color(0xFF5C6785),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          if (institution.founded != null)
                            _StatPill(
                              label: l10n.exploreFoundedEst(
                                '${institution.founded}',
                              ),
                              color: accent,
                            ),
                          const SizedBox(width: 4),
                          if (institution.ranking != null)
                            Flexible(
                              child: _StatPill(
                                label: '⭐ QS ranked',
                                color: const Color(0xFFBF8C00),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Helper widgets
// ─────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});
  final String icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF5C6785),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
