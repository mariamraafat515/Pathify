import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/career_prospects.dart';

/// Reads career_prospects/main from nested program subcollections.
///
/// Supported path: aastmt_colleges/{collegeId}/programs/{programId}/career_prospects/main
/// Same pattern for arab_institutions and universities when those gain programs.
class CareerProspectsRepository {
  CareerProspectsRepository._();
  static final CareerProspectsRepository instance =
      CareerProspectsRepository._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _ref(
    String collection,
    String collegeId,
    String programId,
  ) =>
      _db
          .collection(collection)
          .doc(collegeId)
          .collection('programs')
          .doc(programId)
          .collection('career_prospects')
          .doc('main');

  Future<CareerProspects> getForAastmtProgram({
    required String collegeId,
    required String programId,
  }) async {
    try {
      final doc =
          await _ref('aastmt_colleges', collegeId, programId).get();
      if (doc.exists && doc.data() != null) {
        return CareerProspects.fromMap(doc.data()!);
      }
    } catch (_) {}
    return CareerProspects.unavailable;
  }

  Stream<CareerProspects> watchForAastmtProgram({
    required String collegeId,
    required String programId,
  }) =>
      _ref('aastmt_colleges', collegeId, programId)
          .snapshots()
          .map((doc) => doc.exists && doc.data() != null
              ? CareerProspects.fromMap(doc.data()!)
              : CareerProspects.unavailable)
          .handleError((_) => CareerProspects.unavailable);

  /// Fetches career prospects for a given college; returns null for unknown programs.
  Future<CareerProspects> getForArabInstitutionProgram({
    required String institutionId,
    required String programId,
  }) async {
    try {
      final doc =
          await _ref('arab_institutions', institutionId, programId).get();
      if (doc.exists && doc.data() != null) {
        return CareerProspects.fromMap(doc.data()!);
      }
    } catch (_) {}
    return CareerProspects.unavailable;
  }
}
