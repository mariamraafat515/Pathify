import 'financial_estimate.dart';
import 'models/college_detail.dart';
import 'program_financial_repository.dart';

/// Resolves per-program financial totals for college comparison (REQ-5.4.4).
abstract final class CollegeCompareFinancial {
  CollegeCompareFinancial._();

  static String? defaultProgramId(CollegeDetail college) {
    final bachelor =
        college.programs.where((p) => p.level == 'bachelor').toList();
    if (bachelor.isNotEmpty) return bachelor.first.id;
    if (college.programs.isNotEmpty) return college.programs.first.id;
    return null;
  }

  static Future<int?> totalPerYearForCollege(
    CollegeDetail college, {
    bool cairo = false,
  }) async {
    final programId = defaultProgramId(college);
    if (programId != null) {
      final estimate =
          await ProgramFinancialRepository.instance.getForAastmtProgram(
        collegeId: college.id,
        programId: programId,
      );
      if (estimate.isAvailable) {
        return estimate.totalPerYear(cairo: cairo);
      }
    }
    return FinancialEstimate.forCollege(college).totalEgp;
  }

  static Future<Map<String, int?>> totalsForColleges(
    List<CollegeDetail> colleges, {
    bool cairo = false,
  }) async {
    final entries = await Future.wait(
      colleges.map((c) async => MapEntry(c.id, await totalPerYearForCollege(c, cairo: cairo))),
    );
    return Map.fromEntries(entries);
  }
}
