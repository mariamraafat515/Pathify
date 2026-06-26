import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/local_explore_data.dart';
import '../widgets/program_career_section.dart';

class ProgramDetailScreen extends StatelessWidget {
  const ProgramDetailScreen({
    super.key,
    required this.collegeId,
    required this.programId,
  });

  final String collegeId;
  final String programId;

  @override
  Widget build(BuildContext context) {
    final college = LocalExploreData.collegeById(collegeId);
    if (college == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Program')),
        body: const Center(child: Text('College not found.')),
      );
    }

    final program = college.programs.where((p) => p.id == programId).firstOrNull;
    if (program == null) {
      return Scaffold(
        appBar: AppBar(title: Text(college.shortName ?? college.nameEn)),
        body: const Center(child: Text('Program not found.')),
      );
    }

    return ProgramCareerPage(
      collegeId: collegeId,
      programId: programId,
      programNameEn: program.nameEn,
      accentColor: Color(college.accentArgb),
    );
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    if (it.moveNext()) return it.current;
    return null;
  }
}

void openProgramDetail(
  BuildContext context, {
  required String collegeId,
  required String programId,
}) {
  context.push('/college/$collegeId/program/$programId');
}

