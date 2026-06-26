import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/financial_estimate.dart';
import '../l10n/app_localizations.dart';

class FinancialEstimateCard extends StatelessWidget {
  const FinancialEstimateCard({
    super.key,
    required this.estimate,
    this.accentColor,
  });

  final FinancialEstimate estimate;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = accentColor ?? AppColors.primary;

    if (!estimate.isAvailable) {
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.financialEstimateTitle,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D1B3E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.financialEstimateUnavailable,
              style: const TextStyle(fontSize: 13, color: Color(0xFF888888)),
            ),
          ],
        ),
      );
    }

    String fmt(int? v) =>
        v == null ? l10n.emDash : _formatEgp(v);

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.financialEstimateTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0D1B3E),
            ),
          ),
          if (estimate.cityLabel != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.financialEstimateCity(estimate.cityLabel!),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
          const SizedBox(height: 12),
          _row(l10n.financialTuition, fmt(estimate.tuitionEgp)),
          _row(l10n.financialLiving, fmt(estimate.livingEgp)),
          _row(l10n.financialTransport, fmt(estimate.transportEgp)),
          const Divider(height: 20),
          _row(
            l10n.financialTotalYearly,
            fmt(estimate.totalEgp),
            bold: true,
            color: accent,
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color ?? const Color(0xFF0D1B3E),
            ),
          ),
        ],
      ),
    );
  }

  String _formatEgp(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K EGP';
    return '$n EGP';
  }
}
