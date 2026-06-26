import 'package:flutter/material.dart';

class CollegeProgram {
  final String id;
  final String nameEn;
  final String? nameAr;
  final String level; // bachelor | master | phd | professional
  final int? durationYears;
  final List<String> languages;
  final bool abetAccredited;

  const CollegeProgram({
    required this.id,
    required this.nameEn,
    this.nameAr,
    required this.level,
    this.durationYears,
    this.languages = const ['en'],
    this.abetAccredited = false,
  });

  factory CollegeProgram.fromMap(Map<String, dynamic> m) {
    final l = m['languages'];
    return CollegeProgram(
      id: (m['id'] as String?) ?? '',
      nameEn: (m['nameEn'] as String?) ?? '',
      nameAr: m['nameAr'] as String?,
      level: (m['level'] as String?) ?? 'bachelor',
      durationYears: (m['durationYears'] as num?)?.toInt(),
      languages:
          l is List ? l.map((e) => e.toString()).toList() : const ['en'],
      abetAccredited: m['abetAccredited'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nameEn': nameEn,
        if (nameAr != null) 'nameAr': nameAr,
        'level': level,
        if (durationYears != null) 'durationYears': durationYears,
        'languages': languages,
        'abetAccredited': abetAccredited,
      };
}

class FutureJob {
  final String title;
  final String? salaryRange;
  final String? growthPercent;

  const FutureJob({
    required this.title,
    this.salaryRange,
    this.growthPercent,
  });

  factory FutureJob.fromMap(Map<String, dynamic> m) => FutureJob(
        title: (m['title'] as String?) ?? '',
        salaryRange: m['salaryRange'] as String?,
        growthPercent: m['growthPercent'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        if (salaryRange != null) 'salaryRange': salaryRange,
        if (growthPercent != null) 'growthPercent': growthPercent,
      };
}

class CollegeDetail {
  final String id;
  final String nameEn;
  final String? nameAr;
  final String? shortName;
  final int? founded;
  final String? imageAsset;
  final String emojiIcon;
  final int accentArgb;
  final String? website;
  final String description;
  final List<String> accreditations;
  final List<String> campuses;
  final int programsCount;
  final int studentsEstimate;
  final int employmentRate;
  final List<CollegeProgram> programs;
  final List<FutureJob> futureJobs;
  final int sortOrder;
  final String? deanName;
  final String? websiteGroupId;
  final int? tuitionEgpPerYear;
  final double? admissionMinGrade;
  final String? admissionNotes;
  final List<String> researchAreas;
  final String? contactEmail;
  final List<String> studentClubs;

  const CollegeDetail({
    required this.id,
    required this.nameEn,
    this.nameAr,
    this.shortName,
    this.founded,
    this.imageAsset,
    this.emojiIcon = '🎓',
    this.accentArgb = 0xFF1E3A8A,
    this.website,
    required this.description,
    this.accreditations = const [],
    this.campuses = const [],
    this.programsCount = 0,
    this.studentsEstimate = 0,
    this.employmentRate = 95,
    this.programs = const [],
    this.futureJobs = const [],
    this.sortOrder = 0,
    this.deanName,
    this.websiteGroupId,
    this.tuitionEgpPerYear,
    this.admissionMinGrade,
    this.admissionNotes,
    this.researchAreas = const [],
    this.contactEmail,
    this.studentClubs = const [],
  });

  Color get accentColor => Color(accentArgb);

  factory CollegeDetail.fromMap(String id, Map<String, dynamic> m) {
    final accs = m['accreditations'];
    final camps = m['campuses'];
    final progs = m['programs'];
    final jobs = m['futureJobs'];
    final research = m['researchAreas'];
    final clubs = m['studentClubs'];

    return CollegeDetail(
      id: id,
      nameEn: (m['nameEn'] as String?) ?? '',
      nameAr: m['nameAr'] as String?,
      shortName: m['shortName'] as String?,
      founded: (m['founded'] as num?)?.toInt(),
      imageAsset: m['imageAsset'] as String?,
      emojiIcon: (m['emojiIcon'] as String?) ?? '🎓',
      accentArgb: (m['accentArgb'] as num?)?.toInt() ?? 0xFF1E3A8A,
      website: m['website'] as String?,
      description: (m['description'] as String?) ?? '',
      accreditations:
          accs is List ? accs.map((e) => e.toString()).toList() : [],
      campuses: camps is List ? camps.map((e) => e.toString()).toList() : [],
      programsCount: (m['programsCount'] as num?)?.toInt() ?? 0,
      studentsEstimate: (m['studentsEstimate'] as num?)?.toInt() ?? 0,
      employmentRate: (m['employmentRate'] as num?)?.toInt() ?? 95,
      programs: progs is List
          ? progs
              .map((e) =>
                  CollegeProgram.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : [],
      futureJobs: jobs is List
          ? jobs
              .map((e) =>
                  FutureJob.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : [],
      sortOrder: (m['sortOrder'] as num?)?.toInt() ?? 0,
      deanName: m['deanName'] as String?,
      websiteGroupId: m['websiteGroupId'] as String?,
      tuitionEgpPerYear: (m['tuitionEgpPerYear'] as num?)?.toInt(),
      admissionMinGrade: (m['admissionMinGrade'] as num?)?.toDouble(),
      admissionNotes: m['admissionNotes'] as String?,
      researchAreas: research is List
          ? research.map((e) => e.toString()).toList()
          : const [],
      contactEmail: m['contactEmail'] as String?,
      studentClubs:
          clubs is List ? clubs.map((e) => e.toString()).toList() : const [],
    );
  }

  Map<String, dynamic> toMap() => {
        'nameEn': nameEn,
        if (nameAr != null) 'nameAr': nameAr,
        if (shortName != null) 'shortName': shortName,
        if (founded != null) 'founded': founded,
        if (imageAsset != null) 'imageAsset': imageAsset,
        'emojiIcon': emojiIcon,
        'accentArgb': accentArgb,
        if (website != null) 'website': website,
        'description': description,
        'accreditations': accreditations,
        'campuses': campuses,
        'programsCount': programsCount,
        'studentsEstimate': studentsEstimate,
        'employmentRate': employmentRate,
        'programs': programs.map((p) => p.toMap()).toList(),
        'futureJobs': futureJobs.map((j) => j.toMap()).toList(),
        'sortOrder': sortOrder,
        if (deanName != null) 'deanName': deanName,
        if (websiteGroupId != null) 'websiteGroupId': websiteGroupId,
        if (tuitionEgpPerYear != null) 'tuitionEgpPerYear': tuitionEgpPerYear,
        if (admissionMinGrade != null) 'admissionMinGrade': admissionMinGrade,
        if (admissionNotes != null) 'admissionNotes': admissionNotes,
        'researchAreas': researchAreas,
        if (contactEmail != null) 'contactEmail': contactEmail,
        'studentClubs': studentClubs,
      };
}
