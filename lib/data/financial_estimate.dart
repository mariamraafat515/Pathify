import 'financial_constants.dart';
import 'models/college_detail.dart';

class FinancialEstimate {
  final int? tuitionEgp;
  final int? livingEgp;
  final int? transportEgp;
  final int? totalEgp;
  final String? cityLabel;

  const FinancialEstimate({
    this.tuitionEgp,
    this.livingEgp,
    this.transportEgp,
    this.totalEgp,
    this.cityLabel,
  });

  bool get isAvailable => totalEgp != null;

  static const unavailable = FinancialEstimate();

  static FinancialEstimate forCollege(CollegeDetail college) {
    final tuition = college.tuitionEgpPerYear;
    if (tuition == null) return unavailable;

    final city = _resolveCity(college);
    final living = FinancialConstants.livingCostForCity(city);
    final transport = FinancialConstants.transportEgpPerYear;
    return FinancialEstimate(
      tuitionEgp: tuition,
      livingEgp: living,
      transportEgp: transport,
      totalEgp: tuition + living + transport,
      cityLabel: city,
    );
  }

  static String _resolveCity(CollegeDetail college) {
    for (final campus in college.campuses) {
      final lower = campus.toLowerCase();
      if (lower.contains('cairo')) return 'Cairo';
      if (lower.contains('alex')) return 'Alexandria';
    }
    return 'Alexandria';
  }
}
