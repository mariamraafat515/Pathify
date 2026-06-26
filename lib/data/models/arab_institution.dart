import 'package:flutter/material.dart';

class ArabInstitution {
  final String id;
  final String nameEn;
  final String? nameAr;
  final String countryId;
  final String countryName;
  final String countryFlag;
  final String type; // public | private | semi-private | religious | branch_campus
  final int? founded;
  final String? city;
  final String? website;
  final String description;
  final List<String> faculties;
  final int accentArgb;
  final int sortOrder;
  final String? ranking;
  final String? tuitionRange;
  final List<String> languages;
  final int? studentsCount;
  final int? programsCount;
  final String? contactEmail;

  const ArabInstitution({
    required this.id,
    required this.nameEn,
    this.nameAr,
    required this.countryId,
    required this.countryName,
    required this.countryFlag,
    this.type = 'public',
    this.founded,
    this.city,
    this.website,
    this.description = '',
    this.faculties = const [],
    this.accentArgb = 0xFF1E3A8A,
    this.sortOrder = 0,
    this.ranking,
    this.tuitionRange,
    this.languages = const [],
    this.studentsCount,
    this.programsCount,
    this.contactEmail,
  });

  Color get accentColor => Color(accentArgb);

  String get typeLabel {
    switch (type) {
      case 'public':
        return 'Public';
      case 'private':
        return 'Private';
      case 'semi-private':
        return 'Semi-Private';
      case 'religious':
        return 'Religious';
      case 'branch_campus':
        return 'Branch Campus';
      default:
        return 'University';
    }
  }

  factory ArabInstitution.fromMap(String id, Map<String, dynamic> m) {
    final facs = m['faculties'];
    final langs = m['languages'];
    return ArabInstitution(
      id: id,
      nameEn: (m['nameEn'] as String?) ?? '',
      nameAr: m['nameAr'] as String?,
      countryId: (m['countryId'] as String?) ?? '',
      countryName: (m['countryName'] as String?) ?? '',
      countryFlag: (m['countryFlag'] as String?) ?? '🏫',
      type: (m['type'] as String?) ?? 'public',
      founded: (m['founded'] as num?)?.toInt(),
      city: m['city'] as String?,
      website: m['website'] as String?,
      description: (m['description'] as String?) ?? '',
      faculties:
          facs is List ? facs.map((e) => e.toString()).toList() : const [],
      accentArgb: (m['accentArgb'] as num?)?.toInt() ?? 0xFF1E3A8A,
      sortOrder: (m['sortOrder'] as num?)?.toInt() ?? 0,
      ranking: m['ranking'] as String?,
      tuitionRange: m['tuitionRange'] as String?,
      languages:
          langs is List ? langs.map((e) => e.toString()).toList() : const [],
      studentsCount: (m['studentsCount'] as num?)?.toInt(),
      programsCount: (m['programsCount'] as num?)?.toInt(),
      contactEmail: m['contactEmail'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'nameEn': nameEn,
        if (nameAr != null) 'nameAr': nameAr,
        'countryId': countryId,
        'countryName': countryName,
        'countryFlag': countryFlag,
        'type': type,
        if (founded != null) 'founded': founded,
        if (city != null) 'city': city,
        if (website != null) 'website': website,
        'description': description,
        'faculties': faculties,
        'accentArgb': accentArgb,
        'sortOrder': sortOrder,
        if (ranking != null) 'ranking': ranking,
        if (tuitionRange != null) 'tuitionRange': tuitionRange,
        'languages': languages,
        if (studentsCount != null) 'studentsCount': studentsCount,
        if (programsCount != null) 'programsCount': programsCount,
        if (contactEmail != null) 'contactEmail': contactEmail,
      };
}
