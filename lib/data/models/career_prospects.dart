import 'package:cloud_firestore/cloud_firestore.dart';

class DataSource {
  final String name;
  final String url;
  final String retrievedDate;
  final String? noteEn;
  final String? noteAr;

  const DataSource({
    required this.name,
    required this.url,
    required this.retrievedDate,
    this.noteEn,
    this.noteAr,
  });

  factory DataSource.fromMap(Map<String, dynamic> m) => DataSource(
        name: (m['name'] as String?) ?? '',
        url: (m['url'] as String?) ?? '',
        retrievedDate: (m['retrievedDate'] as String?) ?? '',
        noteEn: m['noteEn'] as String?,
        noteAr: m['noteAr'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'url': url,
        'retrievedDate': retrievedDate,
        if (noteEn != null) 'noteEn': noteEn,
        if (noteAr != null) 'noteAr': noteAr,
      };
}

class JobTitle {
  final String titleEn;
  final String titleAr;
  final int sortOrder;

  const JobTitle({
    required this.titleEn,
    required this.titleAr,
    required this.sortOrder,
  });

  factory JobTitle.fromMap(Map<String, dynamic> m) => JobTitle(
        titleEn: (m['titleEn'] as String?) ?? '',
        titleAr: (m['titleAr'] as String?) ?? '',
        sortOrder: (m['sortOrder'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'titleEn': titleEn,
        'titleAr': titleAr,
        'sortOrder': sortOrder,
      };
}

class SalaryBandEgp {
  final int entryLevelMin;
  final int entryLevelMax;
  final int midCareerMin;
  final int midCareerMax;
  final String period; // 'monthly'
  final String marketScopeEn;
  final String marketScopeAr;

  const SalaryBandEgp({
    required this.entryLevelMin,
    required this.entryLevelMax,
    required this.midCareerMin,
    required this.midCareerMax,
    this.period = 'monthly',
    required this.marketScopeEn,
    required this.marketScopeAr,
  });

  factory SalaryBandEgp.fromMap(Map<String, dynamic> m) => SalaryBandEgp(
        entryLevelMin: (m['entryLevelMin'] as num?)?.toInt() ?? 0,
        entryLevelMax: (m['entryLevelMax'] as num?)?.toInt() ?? 0,
        midCareerMin: (m['midCareerMin'] as num?)?.toInt() ?? 0,
        midCareerMax: (m['midCareerMax'] as num?)?.toInt() ?? 0,
        period: (m['period'] as String?) ?? 'monthly',
        marketScopeEn: (m['marketScopeEn'] as String?) ?? '',
        marketScopeAr: (m['marketScopeAr'] as String?) ?? '',
      );

  Map<String, dynamic> toMap() => {
        'entryLevelMin': entryLevelMin,
        'entryLevelMax': entryLevelMax,
        'midCareerMin': midCareerMin,
        'midCareerMax': midCareerMax,
        'period': period,
        'marketScopeEn': marketScopeEn,
        'marketScopeAr': marketScopeAr,
      };
}

class FutureTrends {
  final String fieldKey;
  final String demandLevel; // 'high' | 'medium' | 'low'
  final double? growthPercentAnnual;
  final String outlookEn;
  final String outlookAr;

  const FutureTrends({
    required this.fieldKey,
    required this.demandLevel,
    this.growthPercentAnnual,
    required this.outlookEn,
    required this.outlookAr,
  });

  factory FutureTrends.fromMap(Map<String, dynamic> m) => FutureTrends(
        fieldKey: (m['fieldKey'] as String?) ?? '',
        demandLevel: (m['demandLevel'] as String?) ?? 'medium',
        growthPercentAnnual:
            (m['growthPercentAnnual'] as num?)?.toDouble(),
        outlookEn: (m['outlookEn'] as String?) ?? '',
        outlookAr: (m['outlookAr'] as String?) ?? '',
      );

  Map<String, dynamic> toMap() => {
        'fieldKey': fieldKey,
        'demandLevel': demandLevel,
        if (growthPercentAnnual != null)
          'growthPercentAnnual': growthPercentAnnual,
        'outlookEn': outlookEn,
        'outlookAr': outlookAr,
      };
}

/// Career prospects for a single academic program.
/// Path: aastmt_colleges/{collegeId}/programs/{programId}/career_prospects/main
class CareerProspects {
  final int schemaVersion;
  final String dataStatus; // 'available' | 'unavailable'
  final String sectionTitleEn;
  final String sectionTitleAr;
  final List<JobTitle> jobTitles;
  final SalaryBandEgp? salaryEgp;
  final int? employmentRatePercent;
  final String? employmentRateNoteEn;
  final FutureTrends? futureTrends;
  final List<DataSource> sources;
  final DateTime? lastUpdatedAt;

  bool get isAvailable => dataStatus == 'available';

  const CareerProspects({
    this.schemaVersion = 1,
    required this.dataStatus,
    this.sectionTitleEn = 'Future Career Prospects',
    this.sectionTitleAr = 'آفاق مهنية مستقبلية',
    this.jobTitles = const [],
    this.salaryEgp,
    this.employmentRatePercent,
    this.employmentRateNoteEn,
    this.futureTrends,
    this.sources = const [],
    this.lastUpdatedAt,
  });

  static const unavailable = CareerProspects(dataStatus: 'unavailable');

  factory CareerProspects.fromMap(Map<String, dynamic> m) {
    final rawJobs = m['jobTitles'];
    final rawSources = m['sources'];
    final rawSalary = m['salaryEgp'];
    final rawTrends = m['futureTrends'];
    final rawTs = m['lastUpdatedAt'];

    return CareerProspects(
      schemaVersion: (m['schemaVersion'] as num?)?.toInt() ?? 1,
      dataStatus: (m['dataStatus'] as String?) ?? 'unavailable',
      sectionTitleEn:
          (m['sectionTitleEn'] as String?) ?? 'Future Career Prospects',
      sectionTitleAr:
          (m['sectionTitleAr'] as String?) ?? 'آفاق مهنية مستقبلية',
      jobTitles: rawJobs is List
          ? rawJobs
              .map((e) => JobTitle.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : [],
      salaryEgp: rawSalary is Map
          ? SalaryBandEgp.fromMap(Map<String, dynamic>.from(rawSalary))
          : null,
      employmentRatePercent:
          (m['employmentRatePercent'] as num?)?.toInt(),
      employmentRateNoteEn: m['employmentRateNoteEn'] as String?,
      futureTrends: rawTrends is Map
          ? FutureTrends.fromMap(Map<String, dynamic>.from(rawTrends))
          : null,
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
        'sectionTitleEn': sectionTitleEn,
        'sectionTitleAr': sectionTitleAr,
        'jobTitles': jobTitles.map((j) => j.toMap()).toList(),
        if (salaryEgp != null) 'salaryEgp': salaryEgp!.toMap(),
        if (employmentRatePercent != null)
          'employmentRatePercent': employmentRatePercent,
        if (employmentRateNoteEn != null)
          'employmentRateNoteEn': employmentRateNoteEn,
        if (futureTrends != null) 'futureTrends': futureTrends!.toMap(),
        'sources': sources.map((s) => s.toMap()).toList(),
        'lastUpdatedAt': lastUpdatedAt != null
            ? Timestamp.fromDate(lastUpdatedAt!)
            : FieldValue.serverTimestamp(),
        'verifiedBy': 'seed_script_v1',
      };
}
