import 'package:flutter/material.dart';

import '../data/career_prospects_repository.dart';
import '../data/program_financial_repository.dart';
import '../data/models/career_prospects.dart';
import '../data/models/program_financial_estimate.dart';
import '../l10n/app_localizations.dart';

/// Full-screen program career + financial view (`/college/:id/program/:pid`).
class ProgramCareerPage extends StatelessWidget {
  const ProgramCareerPage({
    super.key,
    required this.collegeId,
    required this.programId,
    required this.programNameEn,
    required this.accentColor,
  });

  final String collegeId;
  final String programId;
  final String programNameEn;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        title: Text(
          programNameEn,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      body: ProgramCareerLoader(
        collegeId: collegeId,
        programId: programId,
        accentColor: accentColor,
      ),
    );
  }
}

/// Loads career + financial docs and renders the shared body.
class ProgramCareerLoader extends StatefulWidget {
  const ProgramCareerLoader({
    super.key,
    required this.collegeId,
    required this.programId,
    required this.accentColor,
    this.scrollController,
  });

  final String collegeId;
  final String programId;
  final Color accentColor;
  final ScrollController? scrollController;

  @override
  State<ProgramCareerLoader> createState() => _ProgramCareerLoaderState();
}

class _ProgramCareerLoaderState extends State<ProgramCareerLoader> {
  late final Future<(CareerProspects, ProgramFinancialEstimate)> _future;
  bool _sourcesExpanded = false;

  @override
  void initState() {
    super.initState();
    _future = Future.wait([
      CareerProspectsRepository.instance.getForAastmtProgram(
        collegeId: widget.collegeId,
        programId: widget.programId,
      ),
      ProgramFinancialRepository.instance.getForAastmtProgram(
        collegeId: widget.collegeId,
        programId: widget.programId,
      ),
    ]).then((results) =>
        (results[0] as CareerProspects, results[1] as ProgramFinancialEstimate));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<(CareerProspects, ProgramFinancialEstimate)>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData) {
          return Center(child: Text(l10n.careerDataUnavailable));
        }
        final (career, financial) = snapshot.data!;
        return _SheetBody(
          career: career,
          financial: financial,
          accentColor: widget.accentColor,
          sourcesExpanded: _sourcesExpanded,
          onToggleSources: () =>
              setState(() => _sourcesExpanded = !_sourcesExpanded),
          scrollController: widget.scrollController,
        );
      },
    );
  }
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({
    required this.career,
    required this.financial,
    required this.accentColor,
    required this.sourcesExpanded,
    required this.onToggleSources,
    required this.scrollController,
  });

  final CareerProspects career;
  final ProgramFinancialEstimate financial;
  final Color accentColor;
  final bool sourcesExpanded;
  final VoidCallback onToggleSources;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isAr = locale == 'ar';

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // ── Future Career Prospects header ─────────────────────────────
        _sectionHeader(
          icon: Icons.work_outline_rounded,
          label: isAr ? career.sectionTitleAr : career.sectionTitleEn,
          accentColor: accentColor,
        ),
        const SizedBox(height: 10),

        if (!career.isAvailable) ...[
          _unavailableCard(l10n),
        ] else ...[
          // Job titles
          if (career.jobTitles.isNotEmpty) ...[
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.careerJobTitles,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0D1B3E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: career.jobTitles
                        .map((j) => _JobChip(
                              label: isAr ? j.titleAr : j.titleEn,
                              accentColor: accentColor,
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Salary band
          if (career.salaryEgp != null) ...[
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.payments_outlined,
                          size: 16, color: accentColor),
                      const SizedBox(width: 6),
                      Text(
                        l10n.careerSalaryBand,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0D1B3E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _salaryRow(
                    label: l10n.careerEntryLevel,
                    min: career.salaryEgp!.entryLevelMin,
                    max: career.salaryEgp!.entryLevelMax,
                    accentColor: accentColor,
                  ),
                  const SizedBox(height: 6),
                  _salaryRow(
                    label: l10n.careerMidCareer,
                    min: career.salaryEgp!.midCareerMin,
                    max: career.salaryEgp!.midCareerMax,
                    accentColor: accentColor,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isAr
                        ? career.salaryEgp!.marketScopeAr
                        : career.salaryEgp!.marketScopeEn,
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Employment rate
          if (career.employmentRatePercent != null) ...[
            _card(
              child: Row(
                children: [
                  Icon(Icons.trending_up_rounded,
                      size: 16, color: accentColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.careerEmploymentRate,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF5C6785)),
                        ),
                        Text(
                          '${career.employmentRatePercent}%',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                          ),
                        ),
                        if (career.employmentRateNoteEn != null)
                          Text(
                            career.employmentRateNoteEn!,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade500),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Future Trends
          if (career.futureTrends != null) ...[
            _FutureTrendsCard(
              trends: career.futureTrends!,
              accentColor: accentColor,
              isAr: isAr,
            ),
            const SizedBox(height: 10),
          ],
        ],

        // ── Financial Estimate ──────────────────────────────────────────
        _sectionHeader(
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.financialEstimateTitle,
          accentColor: accentColor,
        ),
        const SizedBox(height: 10),
        if (!financial.isAvailable)
          _unavailableCard(l10n)
        else
          _FinancialCard(
            financial: financial,
            accentColor: accentColor,
          ),

        // ── Sources ─────────────────────────────────────────────────────
        if (career.isAvailable && career.sources.isNotEmpty) ...[
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onToggleSources,
            child: Row(
              children: [
                Icon(
                  sourcesExpanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.careerDataSources,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
          if (sourcesExpanded) ...[
            const SizedBox(height: 8),
            ...career.sources.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${s.name} (${s.retrievedDate})${s.noteEn != null ? ' — ${s.noteEn}' : ''}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _card({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      );

  Widget _sectionHeader({
    required IconData icon,
    required String label,
    required Color accentColor,
  }) =>
      Row(
        children: [
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D1B3E),
            ),
          ),
        ],
      );

  Widget _unavailableCard(AppLocalizations l10n) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded,
                size: 18, color: Colors.grey.shade400),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.careerDataUnavailable,
                style:
                    TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
            ),
          ],
        ),
      );

  Widget _salaryRow({
    required String label,
    required int min,
    required int max,
    required Color accentColor,
  }) =>
      Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF5C6785))),
          ),
          Text(
            '${_fmtK(min)} – ${_fmtK(max)} EGP/mo',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
        ],
      );

  String _fmtK(int v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return '$v';
  }
}

class _FutureTrendsCard extends StatefulWidget {
  const _FutureTrendsCard({
    required this.trends,
    required this.accentColor,
    required this.isAr,
  });
  final FutureTrends trends;
  final Color accentColor;
  final bool isAr;

  @override
  State<_FutureTrendsCard> createState() => _FutureTrendsCardState();
}

class _FutureTrendsCardState extends State<_FutureTrendsCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final demandColor = _demandColor(widget.trends.demandLevel);
    final demandLabel = _demandLabel(widget.trends.demandLevel, l10n);

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart_rounded,
                    size: 16, color: widget.accentColor),
                const SizedBox(width: 6),
                Text(
                  l10n.careerFutureTrends,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D1B3E),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: demandColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    demandLabel,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: demandColor,
                    ),
                  ),
                ),
                if (widget.trends.growthPercentAnnual != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    '+${widget.trends.growthPercentAnnual!.toStringAsFixed(0)}% / yr',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                Icon(
                  _expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 10),
              Text(
                widget.isAr
                    ? widget.trends.outlookAr
                    : widget.trends.outlookEn,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.55,
                  color: Color(0xFF444C6B),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _demandColor(String level) {
    switch (level) {
      case 'high':
        return Colors.green.shade700;
      case 'low':
        return Colors.red.shade600;
      default:
        return Colors.orange.shade700;
    }
  }

  String _demandLabel(String level, AppLocalizations l10n) {
    switch (level) {
      case 'high':
        return l10n.demandHigh;
      case 'low':
        return l10n.demandLow;
      default:
        return l10n.demandMedium;
    }
  }
}

class _FinancialCard extends StatefulWidget {
  const _FinancialCard({
    required this.financial,
    required this.accentColor,
  });
  final ProgramFinancialEstimate financial;
  final Color accentColor;

  @override
  State<_FinancialCard> createState() => _FinancialCardState();
}

class _FinancialCardState extends State<_FinancialCard> {
  bool _cairo = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final f = widget.financial;
    final isCairo = _cairo;

    final living = isCairo
        ? (f.livingCairo ?? 55000)
        : (f.livingAlexandria ?? 48000);
    final transport = f.transportEgpPerYear ?? 12000;
    final total = f.totalPerYear(cairo: isCairo);
    final totalProgram = f.totalProgramCost(cairo: isCairo);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // City toggle
          Row(
            children: [
              Text(l10n.financialCityLabel,
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF5C6785))),
              const Spacer(),
              _CityToggle(
                isCairo: isCairo,
                onChanged: (v) => setState(() => _cairo = v),
                accentColor: widget.accentColor,
              ),
            ],
          ),
          if (f.tuitionBandNoteEn != null) ...[
            const SizedBox(height: 6),
            Text(
              f.tuitionBandNoteEn!,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
          const SizedBox(height: 10),
          _row(l10n.financialTuition, _fmtK(f.tuitionEgpPerYear)),
          _row(l10n.financialLiving, _fmtK(living)),
          _row(l10n.financialTransport, _fmtK(transport)),
          const Divider(height: 20),
          _row(l10n.financialTotalYearly, _fmtK(total),
              bold: true, color: widget.accentColor),
          if (totalProgram != null && f.durationYears != null) ...[
            const SizedBox(height: 4),
            _row(
              l10n.financialTotalProgram(f.durationYears!),
              _fmtK(totalProgram),
              bold: true,
              color: Colors.grey.shade700,
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value,
          {bool bold = false, Color? color}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade700)),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    bold ? FontWeight.w800 : FontWeight.w600,
                color: color ?? const Color(0xFF0D1B3E),
              ),
            ),
          ],
        ),
      );

  String _fmtK(int? v) {
    if (v == null) return '—';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M EGP';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K EGP';
    return '$v EGP';
  }
}

class _CityToggle extends StatelessWidget {
  const _CityToggle({
    required this.isCairo,
    required this.onChanged,
    required this.accentColor,
  });
  final bool isCairo;
  final ValueChanged<bool> onChanged;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _btn('Alexandria', !isCairo),
        const SizedBox(width: 4),
        _btn('Cairo', isCairo),
      ],
    );
  }

  Widget _btn(String label, bool active) => GestureDetector(
        onTap: () => onChanged(label == 'Cairo'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color:
                active ? accentColor : accentColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : accentColor,
            ),
          ),
        ),
      );
}

class _JobChip extends StatelessWidget {
  const _JobChip({required this.label, required this.accentColor});
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: accentColor,
        ),
      ),
    );
  }
}
