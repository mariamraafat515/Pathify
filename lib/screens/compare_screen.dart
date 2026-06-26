import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../data/college_compare_financial.dart';
import '../data/explore_repository.dart';
import '../data/models/college_detail.dart';
import '../l10n/app_localizations.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final List<CollegeDetail> _selected = [];
  Map<String, int?> _financialTotals = {};
  bool _loadingFinancial = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _refreshFinancialTotals() async {
    if (_selected.isEmpty) {
      setState(() {
        _financialTotals = {};
        _loadingFinancial = false;
      });
      return;
    }
    setState(() => _loadingFinancial = true);
    final totals = await CollegeCompareFinancial.totalsForColleges(_selected);
    if (mounted) {
      setState(() {
        _financialTotals = totals;
        _loadingFinancial = false;
      });
    }
  }

  void _addCollege(CollegeDetail college) {
    if (_selected.any((c) => c.id == college.id)) return;
    if (_selected.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.compareMaxThree)),
      );
      return;
    }
    setState(() => _selected.add(college));
    _refreshFinancialTotals();
  }

  void _removeCollege(CollegeDetail college) {
    setState(() => _selected.removeWhere((c) => c.id == college.id));
    _refreshFinancialTotals();
  }

  void _clearAll() {
    setState(() => _selected.clear());
    _refreshFinancialTotals();
  }

  Future<void> _openAddSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _AddCollegeSheet(
        selected: _selected,
        onAdd: (college) {
          _addCollege(college);
          Navigator.of(ctx).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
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
        title: Text(
          l10n.compareTitle,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          if (_selected.isNotEmpty)
            TextButton(
              onPressed: _clearAll,
              child: Text(
                l10n.compareClearAll,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
        ],
        elevation: 0,
      ),
      body: _selected.isEmpty
          ? _buildEmptyState(l10n)
          : _buildComparisonView(l10n),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          l10n.compareAddCollege,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.compare_arrows_rounded,
                size: 48,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.compareEmptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D1B3E),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.compareEmptySubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonView(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSelectedChips(),
          const SizedBox(height: 20),
          _buildComparisonTable(l10n),
        ],
      ),
    );
  }

  Widget _buildSelectedChips() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: _selected.map((college) {
        return Chip(
          avatar: Text(
            college.emojiIcon,
            style: const TextStyle(fontSize: 16),
          ),
          label: Text(
            college.shortName ?? college.nameEn.split(' ').take(2).join(' '),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D1B3E),
            ),
          ),
          deleteIcon: const Icon(Icons.close_rounded, size: 16),
          onDeleted: () => _removeCollege(college),
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFE0E0E0)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        );
      }).toList(),
    );
  }

  Widget _buildComparisonTable(AppLocalizations l10n) {
    final rows = _buildRows(l10n);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicWidth(
            child: Column(
              children: [
                _buildTableHeader(l10n),
                ...rows.asMap().entries.map((entry) {
                  final isAlt = entry.key.isOdd;
                  return _buildTableRow(entry.value, isAlt);
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTableHeader(AppLocalizations l10n) {
    return Container(
      color: AppColors.primary,
      child: Row(
        children: [
          _headerCell(l10n.compareCategory, flex: 2, isLabel: true),
          ..._selected.map(
            (c) => _headerCell(
              '${c.emojiIcon} ${c.shortName ?? c.nameEn.split(' ').first}',
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCell(String text, {int flex = 1, bool isLabel = false}) {
    return Flexible(
      flex: flex,
      child: Container(
        width: isLabel ? 130 : 120,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isLabel
                ? Colors.white.withValues(alpha: 0.75)
                : Colors.white,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildTableRow(_CompareRow row, bool isAlt) {
    return Container(
      color: isAlt ? const Color(0xFFF8F9FF) : Colors.white,
      child: Row(
        children: [
          _dataCell(row.label, width: 130, isLabel: true),
          ...row.values.asMap().entries.map((entry) {
            final idx = entry.key;
            final val = entry.value;
            Color? textColor;
            if (row.bestIndex == idx) textColor = const Color(0xFF2E7D32);
            if (row.worstIndex == idx) textColor = const Color(0xFFF57F17);
            return _dataCell(
              val,
              width: 120,
              textColor: textColor,
              highlight: row.bestIndex == idx || row.worstIndex == idx,
              isBest: row.bestIndex == idx,
            );
          }),
        ],
      ),
    );
  }

  Widget _dataCell(
    String text, {
    required double width,
    bool isLabel = false,
    Color? textColor,
    bool highlight = false,
    bool isBest = false,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: highlight
          ? BoxDecoration(
              color: isBest
                  ? const Color(0xFFE8F5E9)
                  : const Color(0xFFFFF8E1),
            )
          : null,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isLabel ? FontWeight.w600 : FontWeight.w500,
          color: textColor ??
              (isLabel
                  ? const Color(0xFF555555)
                  : const Color(0xFF0D1B3E)),
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  List<_CompareRow> _buildRows(AppLocalizations l10n) {
    final dash = l10n.emDash;
    return [
      _CompareRow.text(
        label: l10n.compareCollegeName,
        values: _selected.map((c) => c.nameEn).toList(),
      ),
      _CompareRow.numeric(
        label: l10n.compareFounded,
        values: _selected.map((c) => c.founded?.toDouble()).toList(),
        formatFn: (v) => v != null ? '${v.toInt()}' : dash,
        higherIsBetter: false,
      ),
      _CompareRow.numeric(
        label: l10n.compareCampuses,
        values: _selected.map((c) => c.campuses.length.toDouble()).toList(),
        formatFn: (v) => v != null ? '${v.toInt()}' : dash,
        higherIsBetter: true,
      ),
      _CompareRow.numeric(
        label: l10n.statPrograms,
        values: _selected.map((c) => c.programsCount.toDouble()).toList(),
        formatFn: (v) => v != null ? '${v.toInt()}' : dash,
        higherIsBetter: true,
      ),
      _CompareRow.numeric(
        label: l10n.compareStudentsEst,
        values: _selected.map((c) => c.studentsEstimate.toDouble()).toList(),
        formatFn: (v) => v != null ? '~${_formatNum(v.toInt())}' : dash,
        higherIsBetter: true,
      ),
      _CompareRow.numeric(
        label: l10n.compareEmploymentPct,
        values: _selected.map((c) => c.employmentRate.toDouble()).toList(),
        formatFn: (v) => v != null ? '${v.toInt()}%' : dash,
        higherIsBetter: true,
      ),
      _CompareRow.numeric(
        label: l10n.compareTuitionEgp,
        values:
            _selected.map((c) => c.tuitionEgpPerYear?.toDouble()).toList(),
        formatFn: (v) => v != null ? _formatNum(v.toInt()) : dash,
        higherIsBetter: false,
      ),
      _CompareRow.numeric(
        label: l10n.compareFinancialEstimate,
        values: _selected
            .map((c) => _financialTotals[c.id]?.toDouble())
            .toList(),
        formatFn: (v) {
          if (_loadingFinancial) return '…';
          return v != null ? _formatNum(v.toInt()) : dash;
        },
        higherIsBetter: false,
      ),
      _CompareRow.numeric(
        label: l10n.compareAdmissionMin,
        values: _selected.map((c) => c.admissionMinGrade).toList(),
        formatFn: (v) => v != null ? '${v.toStringAsFixed(0)}%' : dash,
        higherIsBetter: false,
      ),
      _CompareRow.numeric(
        label: l10n.compareAccreditations,
        values: _selected.map((c) => c.accreditations.length.toDouble()).toList(),
        formatFn: (v) => v != null ? '${v.toInt()}' : dash,
        higherIsBetter: true,
      ),
      _CompareRow.text(
        label: l10n.compareContact,
        values: _selected.map((c) => c.contactEmail ?? dash).toList(),
      ),
    ];
  }

  String _formatNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return '$n';
  }
}

class _CompareRow {
  final String label;
  final List<String> values;
  final int? bestIndex;
  final int? worstIndex;

  const _CompareRow({
    required this.label,
    required this.values,
    this.bestIndex,
    this.worstIndex,
  });

  factory _CompareRow.text({
    required String label,
    required List<String> values,
  }) {
    return _CompareRow(label: label, values: values);
  }

  factory _CompareRow.numeric({
    required String label,
    required List<double?> values,
    required String Function(double?) formatFn,
    required bool higherIsBetter,
  }) {
    int? bestIdx;
    int? worstIdx;

    final nonNulls = values
        .asMap()
        .entries
        .where((e) => e.value != null)
        .toList();

    if (nonNulls.length >= 2) {
      final sorted = List.of(nonNulls)
        ..sort((a, b) => a.value!.compareTo(b.value!));
      bestIdx =
          higherIsBetter ? sorted.last.key : sorted.first.key;
      worstIdx =
          higherIsBetter ? sorted.first.key : sorted.last.key;
    }

    return _CompareRow(
      label: label,
      values: values.map(formatFn).toList(),
      bestIndex: bestIdx,
      worstIndex: worstIdx,
    );
  }
}

class _AddCollegeSheet extends StatefulWidget {
  const _AddCollegeSheet({
    required this.selected,
    required this.onAdd,
  });

  final List<CollegeDetail> selected;
  final void Function(CollegeDetail) onAdd;

  @override
  State<_AddCollegeSheet> createState() => _AddCollegeSheetState();
}

class _AddCollegeSheetState extends State<_AddCollegeSheet> {
  late List<CollegeDetail> _all;
  late List<CollegeDetail> _filtered;

  @override
  void initState() {
    super.initState();
    _all = [];
    _filtered = [];
    ExploreRepository.instance.fetchAastmtColleges().then((list) {
      if (!mounted) return;
      setState(() {
        _all = list;
        _filtered = list;
      });
    });
  }

  void _search(String q) {
    final lower = q.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? _all
          : _all.where((c) {
              return c.nameEn.toLowerCase().contains(lower) ||
                  (c.nameAr?.toLowerCase().contains(lower) ?? false) ||
                  (c.shortName?.toLowerCase().contains(lower) ?? false);
            }).toList();
    });
  }

  bool _isSelected(CollegeDetail c) =>
      widget.selected.any((s) => s.id == c.id);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final maxReached = widget.selected.length >= 3;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.compareSelectCollege,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D1B3E),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  autofocus: true,
                  onChanged: _search,
                  decoration: InputDecoration(
                    hintText: l10n.compareSearchColleges,
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F7FF),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final college = _filtered[index];
                final selected = _isSelected(college);
                final disabled = !selected && maxReached;

                return Opacity(
                  opacity: disabled ? 0.4 : 1.0,
                  child: InkWell(
                    onTap: disabled
                        ? null
                        : selected
                            ? null
                            : () => widget.onAdd(college),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Color(college.accentArgb)
                                  .withValues(alpha: 0.12),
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
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0D1B3E),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (college.shortName != null)
                                  Text(
                                    college.shortName!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF888888),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                              size: 22,
                            )
                          else
                            Icon(
                              Icons.add_circle_outline_rounded,
                              color: disabled
                                  ? Colors.grey
                                  : AppColors.primary,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
