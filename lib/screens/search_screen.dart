import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../data/explore_repository.dart';
import '../data/search_filters.dart';
import '../l10n/app_localizations.dart';
import '../data/models/arab_institution.dart';
import '../data/models/college_detail.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;

  List<CollegeDetail> _collegeResults = [];
  List<ArabInstitution> _institutionResults = [];
  List<CollegeDetail> _allColleges = [];
  List<ArabInstitution> _allInstitutions = [];
  String _query = '';
  SearchFilters _filters = SearchFilters.none;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  Future<void> _loadCatalog() async {
    final repo = ExploreRepository.instance;
    final colleges = await repo.fetchAastmtColleges();
    final institutions = await repo.fetchArabInstitutions();
    if (!mounted) return;
    setState(() {
      _allColleges = colleges;
      _allInstitutions = institutions;
    });
    if (_query.isNotEmpty) {
      _performSearch(_query);
    }
  }

  List<String> _popularTerms(AppLocalizations l10n) => [
        l10n.searchTermEngineering,
        l10n.searchTermMaritime,
        l10n.searchTermAI,
        l10n.searchTermMedicine,
        l10n.searchTermBusiness,
      ];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(value.trim());
    });
  }

  void _performSearch(String query) {
    if (!mounted) return;
    setState(() => _query = query);

    if (query.isEmpty && !_filters.hasActiveFilters) {
      setState(() {
        _collegeResults = [];
        _institutionResults = [];
      });
      return;
    }

    final q = query.toLowerCase();

    final colleges = _allColleges.where((c) {
      if (q.isNotEmpty) {
        final textMatch = c.nameEn.toLowerCase().contains(q) ||
            (c.nameAr?.toLowerCase().contains(q) ?? false) ||
            (c.shortName?.toLowerCase().contains(q) ?? false);
        if (!textMatch) return false;
      }
      return _matchesCollegeFilters(c);
    }).toList();

    final institutions = _allInstitutions.where((inst) {
      if (q.isNotEmpty) {
        final textMatch = inst.nameEn.toLowerCase().contains(q) ||
            (inst.nameAr?.toLowerCase().contains(q) ?? false) ||
            inst.countryName.toLowerCase().contains(q);
        if (!textMatch) return false;
      }
      return _matchesInstitutionFilters(inst);
    }).toList();

    setState(() {
      _collegeResults = colleges;
      _institutionResults = institutions;
    });
  }

  bool _matchesCollegeFilters(CollegeDetail c) {
    if (_filters.city != null && _filters.city!.isNotEmpty) {
      final city = _filters.city!.toLowerCase();
      final inCampus =
          c.campuses.any((campus) => campus.toLowerCase().contains(city));
      if (!inCampus) return false;
    }
    final tuition = c.tuitionEgpPerYear;
    if (_filters.tuitionMin != null &&
        (tuition == null || tuition < _filters.tuitionMin!)) {
      return false;
    }
    if (_filters.tuitionMax != null &&
        (tuition == null || tuition > _filters.tuitionMax!)) {
      return false;
    }
    if (_filters.language != null && _filters.language!.isNotEmpty) {
      final lang = _filters.language!.toLowerCase();
      final langs = c.programs.expand((p) => p.languages).toSet();
      if (!langs.any((l) => l.toLowerCase().contains(lang))) return false;
    }
    return true;
  }

  bool _matchesInstitutionFilters(ArabInstitution inst) {
    if (_filters.city != null && _filters.city!.isNotEmpty) {
      final city = _filters.city!.toLowerCase();
      if (!inst.countryName.toLowerCase().contains(city) &&
          !inst.nameEn.toLowerCase().contains(city) &&
          !(inst.nameAr?.toLowerCase().contains(city) ?? false)) {
        return false;
      }
    }
    return true;
  }

  Future<void> _openFilters(AppLocalizations l10n) async {
    final cityCtrl = TextEditingController(text: _filters.city ?? '');
    final minCtrl = TextEditingController(
      text: _filters.tuitionMin?.toString() ?? '',
    );
    final maxCtrl = TextEditingController(
      text: _filters.tuitionMax?.toString() ?? '',
    );
    String? language = _filters.language;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.searchFilters,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: cityCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.searchFilterCity,
                      hintText: l10n.searchFilterCityHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.searchFilterTuitionMin,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.searchFilterTuitionMax,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    value: language,
                    decoration: InputDecoration(
                      labelText: l10n.searchFilterLanguage,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.searchFilterLanguageAny),
                      ),
                      DropdownMenuItem(
                        value: 'en',
                        child: Text(l10n.searchFilterLanguageEn),
                      ),
                      DropdownMenuItem(
                        value: 'ar',
                        child: Text(l10n.searchFilterLanguageAr),
                      ),
                    ],
                    onChanged: (v) => setSheet(() => language = v),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() => _filters = SearchFilters.none);
                            _performSearch(_query);
                            Navigator.pop(ctx);
                          },
                          child: Text(l10n.searchFilterClear),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              _filters = SearchFilters(
                                city: cityCtrl.text.trim().isEmpty
                                    ? null
                                    : cityCtrl.text.trim(),
                                tuitionMin: int.tryParse(minCtrl.text.trim()),
                                tuitionMax: int.tryParse(maxCtrl.text.trim()),
                                language: language,
                              );
                            });
                            _performSearch(_query);
                            Navigator.pop(ctx);
                          },
                          child: Text(l10n.searchFilterApply),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _applyQuickSearch(String term) {
    _controller.text = term;
    _performSearch(term);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(l10n),
            _buildSearchBar(l10n),
            Expanded(
              child: _query.isEmpty && !_filters.hasActiveFilters
                  ? _buildDefaultState(l10n)
                  : _buildResults(l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.searchScreenTitle,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D1B3E),
              ),
            ),
          ),
          IconButton(
            onPressed: () => _openFilters(l10n),
            icon: Badge(
              isLabelVisible: _filters.hasActiveFilters,
              child: const Icon(Icons.tune_rounded, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: _onSearchChanged,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          hintText: l10n.searchHint,
          hintStyle: const TextStyle(
            color: Color(0xFFAAAAAA),
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
            size: 22,
          ),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: const Color(0xFFAAAAAA),
                  onPressed: () {
                    _controller.clear();
                    _performSearch('');
                  },
                )
              : null,
          filled: true,
          fillColor: const Color(0xFFF5F7FF),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFE8ECFF),
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultState(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.popularSearches,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF888888),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _popularTerms(l10n).map((term) {
              return GestureDetector(
                onTap: () => _applyQuickSearch(term),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    term,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 36),
          Center(
            child: Column(
              children: [
                const Text('🔍', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 16),
                Text(
                  l10n.searchFindCollegesTitle,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D1B3E),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.searchFindCollegesBody,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.grey.shade500,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(AppLocalizations l10n) {
    final hasColleges = _collegeResults.isNotEmpty;
    final hasInstitutions = _institutionResults.isNotEmpty;
    final hasAny = hasColleges || hasInstitutions;

    if (!hasAny) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔍', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 16),
              Text(
                l10n.searchNoResultsFor(_query),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0D1B3E),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.searchTryDifferentKeywords,
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.grey.shade500,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        if (hasColleges) ...[
          _SectionHeader(
            title: l10n.searchAaastmtColleges,
            count: _collegeResults.length,
          ),
          const SizedBox(height: 6),
          ..._collegeResults.map(
            (c) => _CollegeTile(
              college: c,
              onTap: () => context.push('/college/${c.id}'),
            ),
          ),
          if (hasInstitutions) const SizedBox(height: 8),
        ],
        if (hasInstitutions) ...[
          _SectionHeader(
            title: l10n.searchArabInstitutions,
            count: _institutionResults.length,
          ),
          const SizedBox(height: 6),
          ..._institutionResults.map(
            (inst) => _InstitutionTile(
              institution: inst,
              onTap: () => context.push('/arab-institution/${inst.id}'),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF888888),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollegeTile extends StatelessWidget {
  const _CollegeTile({required this.college, required this.onTap});

  final CollegeDetail college;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Color(college.accentArgb).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                college.emojiIcon,
                style: const TextStyle(fontSize: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    college.nameEn,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D1B3E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (college.shortName != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      college.shortName!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF888888),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: Color(0xFFCCCCCC),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstitutionTile extends StatelessWidget {
  const _InstitutionTile({
    required this.institution,
    required this.onTap,
  });

  final ArabInstitution institution;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      institution.countryFlag,
      institution.countryName,
      if (institution.city != null) institution.city!,
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Color(institution.accentArgb).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                institution.countryFlag,
                style: const TextStyle(fontSize: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    institution.nameEn,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D1B3E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF888888),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: Color(0xFFCCCCCC),
            ),
          ],
        ),
      ),
    );
  }
}
