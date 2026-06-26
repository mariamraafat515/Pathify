import 'package:cloud_firestore/cloud_firestore.dart';

import 'local_explore_data.dart';
import 'models/arab_institution.dart';
import 'models/college_detail.dart';

/// Repository for AASTMT colleges and Arab-country institutions.
/// Reads Firestore first; falls back to [LocalExploreData] when empty or offline.
class ExploreRepository {
  ExploreRepository._();
  static final ExploreRepository instance = ExploreRepository._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ──────────────────────────────────────────────
  // AASTMT Colleges
  // ──────────────────────────────────────────────

  List<CollegeDetail> _parseAastmtColleges(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    final list = <CollegeDetail>[];
    for (final d in snap.docs) {
      try {
        list.add(CollegeDetail.fromMap(d.id, d.data()));
      } catch (_) {
        continue;
      }
    }
    return list;
  }

  CollegeDetail? _localAastmtCollege(String id) {
    for (final c in LocalExploreData.aastmtColleges) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// One-shot fetch: Firestore when populated, else bundled data.
  Future<List<CollegeDetail>> fetchAastmtColleges() async {
    try {
      final snap = await _db
          .collection('aastmt_colleges')
          .orderBy('sortOrder')
          .get();
      final list = _parseAastmtColleges(snap);
      if (list.isNotEmpty) return list;
    } catch (_) {}
    return List<CollegeDetail>.from(LocalExploreData.aastmtColleges);
  }

  Stream<List<CollegeDetail>> watchAastmtColleges() async* {
    try {
      await for (final snap
          in _db.collection('aastmt_colleges').orderBy('sortOrder').snapshots()) {
        final list = _parseAastmtColleges(snap);
        yield list.isNotEmpty
            ? list
            : List<CollegeDetail>.from(LocalExploreData.aastmtColleges);
      }
    } catch (_) {
      yield List<CollegeDetail>.from(LocalExploreData.aastmtColleges);
    }
  }

  Future<CollegeDetail?> getAastmtCollege(String id) async {
    try {
      final doc = await _db.collection('aastmt_colleges').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return CollegeDetail.fromMap(doc.id, doc.data()!);
      }
    } catch (_) {}
    return _localAastmtCollege(id);
  }

  // ──────────────────────────────────────────────
  // Arab Institutions
  // ──────────────────────────────────────────────

  List<ArabInstitution> _parseArabInstitutions(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    final list = <ArabInstitution>[];
    for (final d in snap.docs) {
      try {
        list.add(ArabInstitution.fromMap(d.id, d.data()));
      } catch (_) {
        continue;
      }
    }
    return list;
  }

  ArabInstitution? _localArabInstitution(String id) {
    for (final i in LocalExploreData.arabInstitutions) {
      if (i.id == id) return i;
    }
    return null;
  }

  Future<List<ArabInstitution>> fetchArabInstitutions({String? countryId}) async {
    try {
      Query<Map<String, dynamic>> q = _db
          .collection('arab_institutions')
          .orderBy('sortOrder');
      if (countryId != null && countryId.isNotEmpty) {
        q = _db
            .collection('arab_institutions')
            .where('countryId', isEqualTo: countryId)
            .orderBy('sortOrder');
      }
      final snap = await q.get();
      final list = _parseArabInstitutions(snap);
      if (list.isNotEmpty) return list;
    } catch (_) {}
    final local = LocalExploreData.arabInstitutions;
    if (countryId == null || countryId.isEmpty) {
      return List<ArabInstitution>.from(local);
    }
    return local.where((i) => i.countryId == countryId).toList();
  }

  Stream<List<ArabInstitution>> watchArabInstitutions({String? countryId}) async* {
    try {
      Query<Map<String, dynamic>> q = _db
          .collection('arab_institutions')
          .orderBy('sortOrder');
      if (countryId != null && countryId.isNotEmpty) {
        q = _db
            .collection('arab_institutions')
            .where('countryId', isEqualTo: countryId)
            .orderBy('sortOrder');
      }
      await for (final snap in q.snapshots()) {
        final list = _parseArabInstitutions(snap);
        if (list.isNotEmpty) {
          yield list;
        } else if (countryId == null || countryId.isEmpty) {
          yield List<ArabInstitution>.from(LocalExploreData.arabInstitutions);
        } else {
          yield LocalExploreData.arabInstitutions
              .where((i) => i.countryId == countryId)
              .toList();
        }
      }
    } catch (_) {
      yield await fetchArabInstitutions(countryId: countryId);
    }
  }

  Future<ArabInstitution?> getArabInstitution(String id) async {
    try {
      final doc = await _db.collection('arab_institutions').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return ArabInstitution.fromMap(doc.id, doc.data()!);
      }
    } catch (_) {}
    return _localArabInstitution(id);
  }

  /// Returns distinct country ids present in the collection.
  Future<List<Map<String, String>>> getArabCountries() async {
    try {
      final snap = await _db
          .collection('arab_institutions')
          .orderBy('countryName')
          .get();
      if (snap.docs.isNotEmpty) {
        final seen = <String>{};
        final result = <Map<String, String>>[];
        for (final d in snap.docs) {
          final cId = (d.data()['countryId'] as String?) ?? '';
          if (cId.isNotEmpty && seen.add(cId)) {
            result.add({
              'id': cId,
              'name': (d.data()['countryName'] as String?) ?? cId,
              'flag': (d.data()['countryFlag'] as String?) ?? '🏫',
            });
          }
        }
        if (result.isNotEmpty) return result;
      }
    } catch (_) {}
    return LocalExploreData.arabCountries;
  }
}
