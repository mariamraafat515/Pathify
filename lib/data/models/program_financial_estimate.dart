import 'package:cloud_firestore/cloud_firestore.dart';

import 'career_prospects.dart' show DataSource;
import '../financial_constants.dart';

/// Per-program financial estimate.
/// Path: aastmt_colleges/{collegeId}/programs/{programId}/financial_estimate/main
class ProgramFinancialEstimate {
  final int schemaVersion;
  final String dataStatus; // 'available' | 'unavailable'
  final int? tuitionEgpPerYear;
  final String? tuitionBandNoteEn;
  final String? tuitionBandNoteAr;
  final int? livingAlexandria;
  final int? livingCairo;
  final int? transportEgpPerYear;
  final int? durationYears;
  final List<DataSource> sources;
  final DateTime? lastUpdatedAt;

  bool get isAvailable => dataStatus == 'available' && tuitionEgpPerYear != null;

  const ProgramFinancialEstimate({
    this.schemaVersion = 1,
    required this.dataStatus,
    this.tuitionEgpPerYear,
    this.tuitionBandNoteEn,
    this.tuitionBandNoteAr,
    this.livingAlexandria,
    this.livingCairo,
    this.transportEgpPerYear,
    this.durationYears,
    this.sources = const [],
    this.lastUpdatedAt,
  });

  static const unavailable = ProgramFinancialEstimate(dataStatus: 'unavailable');

  int totalPerYear({bool cairo = false}) {
    final tuition = tuitionEgpPerYear ?? 0;
    final living = cairo
        ? (livingCairo ?? FinancialConstants.cairoLivingEgpPerYear)
        : (livingAlexandria ?? FinancialConstants.alexandriaLivingEgpPerYear);
    final transport = transportEgpPerYear ?? FinancialConstants.transportEgpPerYear;
    return tuition + living + transport;
  }

  int? totalProgramCost({bool cairo = false}) {
    if (durationYears == null) return null;
    return totalPerYear(cairo: cairo) * durationYears!;
  }

  factory ProgramFinancialEstimate.fromMap(Map<String, dynamic> m) {
    final rawSources = m['sources'];
    final rawTs = m['lastUpdatedAt'];

    return ProgramFinancialEstimate(
      schemaVersion: (m['schemaVersion'] as num?)?.toInt() ?? 1,
      dataStatus: (m['dataStatus'] as String?) ?? 'unavailable',
      tuitionEgpPerYear: (m['tuitionEgpPerYear'] as num?)?.toInt(),
      tuitionBandNoteEn: m['tuitionBandNoteEn'] as String?,
      tuitionBandNoteAr: m['tuitionBandNoteAr'] as String?,
      livingAlexandria: (m['livingAlexandria'] as num?)?.toInt(),
      livingCairo: (m['livingCairo'] as num?)?.toInt(),
      transportEgpPerYear: (m['transportEgpPerYear'] as num?)?.toInt(),
      durationYears: (m['durationYears'] as num?)?.toInt(),
      sources: rawSources is List
          ? rawSources
              .map((e) =>
                  DataSource.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : [],
      lastUpdatedAt:
          rawTs is Timestamp ? rawTs.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'schemaVersion': schemaVersion,
        'dataStatus': dataStatus,
        if (tuitionEgpPerYear != null) 'tuitionEgpPerYear': tuitionEgpPerYear,
        if (tuitionBandNoteEn != null) 'tuitionBandNoteEn': tuitionBandNoteEn,
        if (tuitionBandNoteAr != null) 'tuitionBandNoteAr': tuitionBandNoteAr,
        if (livingAlexandria != null) 'livingAlexandria': livingAlexandria,
        if (livingCairo != null) 'livingCairo': livingCairo,
        if (transportEgpPerYear != null) 'transportEgpPerYear': transportEgpPerYear,
        if (durationYears != null) 'durationYears': durationYears,
        'sources': sources.map((s) => s.toMap()).toList(),
        'lastUpdatedAt': lastUpdatedAt != null
            ? Timestamp.fromDate(lastUpdatedAt!)
            : FieldValue.serverTimestamp(),
      };
}
