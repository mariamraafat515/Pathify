import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/program_financial_estimate.dart';

/// Reads financial_estimate/main from nested program subcollections.
///
/// Path: aastmt_colleges/{collegeId}/programs/{programId}/financial_estimate/main
class ProgramFinancialRepository {
  ProgramFinancialRepository._();
  static final ProgramFinancialRepository instance =
      ProgramFinancialRepository._();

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
          .collection('financial_estimate')
          .doc('main');

  Future<ProgramFinancialEstimate> getForAastmtProgram({
    required String collegeId,
    required String programId,
  }) async {
    try {
      final doc =
          await _ref('aastmt_colleges', collegeId, programId).get();
      if (doc.exists && doc.data() != null) {
        return ProgramFinancialEstimate.fromMap(doc.data()!);
      }
    } catch (_) {}
    return ProgramFinancialEstimate.unavailable;
  }

  Stream<ProgramFinancialEstimate> watchForAastmtProgram({
    required String collegeId,
    required String programId,
  }) =>
      _ref('aastmt_colleges', collegeId, programId)
          .snapshots()
          .map((doc) => doc.exists && doc.data() != null
              ? ProgramFinancialEstimate.fromMap(doc.data()!)
              : ProgramFinancialEstimate.unavailable)
          .handleError((_) => ProgramFinancialEstimate.unavailable);
}
