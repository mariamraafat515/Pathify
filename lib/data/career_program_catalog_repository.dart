import 'package:cloud_firestore/cloud_firestore.dart';

import 'local_career_demand.dart';
import 'local_explore_data.dart';
import 'models/career_prospects.dart';

/// Labor-market program listing for INSIGHTS browse and admin gaps.
class CareerProgramListing {
  const CareerProgramListing({
    required this.collegeId,
    required this.programId,
    required this.programNameEn,
    required this.programNameAr,
    required this.collegeNameEn,
    required this.collegeNameAr,
    required this.dataStatus,
    this.demandLevel,
    this.fieldKey,
    this.entrySalaryMin,
    this.entrySalaryMax,
  });

  final String collegeId;
  final String programId;
  final String programNameEn;
  final String programNameAr;
  final String collegeNameEn;
  final String collegeNameAr;
  final String dataStatus;
  final String? demandLevel;
  final String? fieldKey;
  final int? entrySalaryMin;
  final int? entrySalaryMax;

  bool get isAvailable => dataStatus == 'available';

  String get pathKey => '$collegeId/$programId';
}

class CareerProgramCatalogRepository {
  CareerProgramCatalogRepository._();
  static final instance = CareerProgramCatalogRepository._();

  final _db = FirebaseFirestore.instance;

  /// Offline catalog aligned with [LocalCareerDemand] (from career seed data).
  static List<CareerProgramListing> localBachelorListings() {
    final listings = <CareerProgramListing>[];
    for (final college in LocalExploreData.aastmtColleges) {
      for (final p in college.programs.where((p) => p.level == 'bachelor')) {
        listings.add(
          CareerProgramListing(
            collegeId: college.id,
            programId: p.id,
            programNameEn: p.nameEn,
            programNameAr: p.nameAr ?? p.nameEn,
            collegeNameEn: college.nameEn,
            collegeNameAr: college.nameAr ?? college.nameEn,
            dataStatus: 'available',
            demandLevel:
                LocalCareerDemand.demandLevelFor(college.id, p.id),
          ),
        );
      }
    }
    return listings;
  }

  Stream<List<CareerProgramListing>> watchPrograms({
    String? demandLevel,
    bool availableOnly = true,
  }) {
    Query<Map<String, dynamic>> query =
        _db.collectionGroup('career_prospects');

    if (availableOnly) {
      query = query.where('dataStatus', isEqualTo: 'available');
    }

    return query.snapshots().map((snap) {
      final listings = snap.docs
          .map(_listingFromDoc)
          .whereType<CareerProgramListing>()
          .map(_withResolvedDemand)
          .toList();
      return _applyDemandFilter(listings, demandLevel);
    });
  }

  Stream<List<CareerProgramListing>> watchUnavailablePrograms() {
    return _db
        .collectionGroup('career_prospects')
        .where('dataStatus', isEqualTo: 'unavailable')
        .snapshots()
        .map((snap) {
      final listings = snap.docs.map(_listingFromDoc).whereType<CareerProgramListing>().toList()
        ..sort((a, b) => a.pathKey.compareTo(b.pathKey));
      return listings;
    });
  }

  CareerProgramListing? _listingFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    if (doc.id != 'main') return null;

    final programRef = doc.reference.parent.parent;
    final collegeRef = programRef?.parent.parent;
    if (programRef == null || collegeRef == null) return null;
    if (collegeRef.parent.id != 'aastmt_colleges') return null;

    final collegeId = collegeRef.id;
    final programId = programRef.id;
    final college = LocalExploreData.collegeById(collegeId);
    if (college == null) return null;

    final program = college.programs.where((p) => p.id == programId).firstOrNull;
    if (program == null) return null;

    final career = CareerProspects.fromMap(doc.data());
    final salary = career.salaryEgp;

    return CareerProgramListing(
      collegeId: collegeId,
      programId: programId,
      programNameEn: program.nameEn,
      programNameAr: program.nameAr ?? program.nameEn,
      collegeNameEn: college.nameEn,
      collegeNameAr: college.nameAr ?? college.nameEn,
      dataStatus: career.dataStatus,
      demandLevel: career.futureTrends?.demandLevel,
      fieldKey: career.futureTrends?.fieldKey,
      entrySalaryMin: salary?.entryLevelMin,
      entrySalaryMax: salary?.entryLevelMax,
    );
  }

  CareerProgramListing _withResolvedDemand(CareerProgramListing listing) {
    final resolved = listing.demandLevel?.trim().toLowerCase();
    if (resolved != null && resolved.isNotEmpty) {
      return listing;
    }
    return CareerProgramListing(
      collegeId: listing.collegeId,
      programId: listing.programId,
      programNameEn: listing.programNameEn,
      programNameAr: listing.programNameAr,
      collegeNameEn: listing.collegeNameEn,
      collegeNameAr: listing.collegeNameAr,
      dataStatus: listing.dataStatus,
      demandLevel:
          LocalCareerDemand.demandLevelFor(listing.collegeId, listing.programId),
      fieldKey: listing.fieldKey,
      entrySalaryMin: listing.entrySalaryMin,
      entrySalaryMax: listing.entrySalaryMax,
    );
  }

  List<CareerProgramListing> _applyDemandFilter(
    List<CareerProgramListing> listings,
    String? demandLevel,
  ) {
    if (demandLevel == null || demandLevel.isEmpty || demandLevel == 'all') {
      return List<CareerProgramListing>.from(listings)
        ..sort((a, b) => a.programNameEn.compareTo(b.programNameEn));
    }
    final want = demandLevel.toLowerCase();
    return listings
        .where((l) => (l.demandLevel ?? '').toLowerCase() == want)
        .toList()
      ..sort((a, b) => a.programNameEn.compareTo(b.programNameEn));
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    if (it.moveNext()) return it.current;
    return null;
  }
}
