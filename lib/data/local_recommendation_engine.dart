import 'local_explore_data.dart';
import 'models/college_detail.dart';
import 'recommendation_repository.dart';

/// Rule-based college recommendations from survey answers (no Gemini / no prepaid credits).
abstract final class LocalRecommendationEngine {
  LocalRecommendationEngine._();

  static const Map<String, List<String>> _interestKeywords = {
    'EG-AASTMT-CIT': [
      'computer',
      'computing',
      'software',
      'programming',
      'technology',
      'cyber',
      'data',
      'information',
      'it',
    ],
    'EG-AASTMT-COE': [
      'engineering',
      'engineer',
      'math',
      'mathematics',
      'physics',
      'mechanical',
      'civil',
      'electrical',
      'construction',
    ],
    'EG-AASTMT-CAI': [
      'artificial intelligence',
      ' ai ',
      'machine learning',
      'robotics',
      'robot',
      'deep learning',
    ],
    'EG-AASTMT-CMTT': [
      'maritime',
      'marine',
      'shipping',
      'navy',
      'vessel',
      'port',
      'deck',
    ],
    'EG-AASTMT-CMT': [
      'management',
      'business',
      'mba',
      'leadership',
      'administration',
    ],
    'EG-AASTMT-CITL': [
      'logistics',
      'transport',
      'supply chain',
      'shipping',
      'freight',
    ],
    'EG-AASTMT-AAGSB': [
      'business',
      'economics',
      'finance',
      'accounting',
      'marketing',
      'entrepreneur',
    ],
    'EG-AASTMT-CDM': [
      'dentistry',
      'dental',
      'teeth',
      'oral',
    ],
    'EG-AASTMT-CPH': [
      'pharmacy',
      'pharmaceutical',
      'drug',
      'chemistry',
    ],
    'EG-AASTMT-CLC': [
      'language',
      'translation',
      'communication',
      'linguistics',
      'english',
      'arabic',
    ],
    'EG-AASTMT-CL': [
      'law',
      'legal',
      'lawyer',
      'justice',
    ],
    'EG-AASTMT-COM': [
      'medicine',
      'medical',
      'doctor',
      'physician',
      'surgery',
      'health',
    ],
  };

  static List<RecommendationResult> compute(Map<String, dynamic> answers) {
    final corpus = _buildCorpus(answers);
    final gpa = _parseGpa(answers['q05_gpa']);
    final budget = _parseBudget(answers['q15_tuition_budget']);

    final scored = <({CollegeDetail college, int score, List<String> reasons})>[];

    for (final college in LocalExploreData.aastmtColleges) {
      var score = 0;
      final reasons = <String>[];

      final keywords = _interestKeywords[college.id] ?? [];
      for (final kw in keywords) {
        if (corpus.contains(kw)) {
          score += 12;
          if (reasons.length < 3) {
            reasons.add(_keywordLabel(kw));
          }
        }
      }

      for (final program in college.programs) {
        final p = program.nameEn.toLowerCase();
        if (corpus.contains(p) || p.split(' ').any((w) => w.length > 3 && corpus.contains(w))) {
          score += 8;
          if (reasons.length < 3) reasons.add(program.nameEn);
        }
      }

      if (gpa != null && college.admissionMinGrade != null) {
        if (gpa >= college.admissionMinGrade!) {
          score += 15;
          reasons.add('Your GPA fits admission (min ${college.admissionMinGrade}%)');
        } else if (gpa >= college.admissionMinGrade! - 5) {
          score += 5;
        } else {
          score -= 10;
        }
      }

      if (budget != null && college.tuitionEgpPerYear != null) {
        if (budget >= college.tuitionEgpPerYear!) {
          score += 10;
          if (reasons.length < 4) {
            reasons.add('Within your stated tuition budget');
          }
        } else if (budget >= college.tuitionEgpPerYear! * 0.85) {
          score += 4;
        }
      }

      score += (college.employmentRate / 10).round();

      if (score > 0) {
        scored.add((college: college, score: score, reasons: reasons));
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));

    if (scored.isEmpty) {
      return _defaultTopThree();
    }

    final top = scored.take(5).toList();
    final maxScore = top.first.score;

    return top.map((entry) {
      final pct = maxScore <= 0
          ? 70
          : (55 + (entry.score / maxScore * 40)).round().clamp(55, 98);
      final programs = entry.college.programs
          .take(3)
          .map((p) => p.nameEn)
          .toList();
      return RecommendationResult(
        collegeId: entry.college.id,
        collegeName: entry.college.nameEn,
        confidencePct: pct,
        justification: _justification(entry.college, entry.reasons, answers),
        topPrograms: programs,
        isOffline: false,
      );
    }).toList();
  }

  static String _buildCorpus(Map<String, dynamic> answers) {
    final buf = StringBuffer();
    for (final value in answers.values) {
      if (value is List) {
        for (final v in value) {
          buf.write(' ${v.toString().toLowerCase()}');
        }
      } else {
        buf.write(' ${value.toString().toLowerCase()}');
      }
    }
    return ' ${buf.toString()} ';
  }

  static double? _parseGpa(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().replaceAll('%', '').trim();
    final n = double.tryParse(s.replaceAll(',', '.'));
    if (n == null) return null;
    if (n <= 4.5 && n > 0) return (n / 4.0 * 100).clamp(0, 100);
    return n.clamp(0, 100);
  }

  static int? _parseBudget(dynamic raw) {
    if (raw == null) return null;
    final digits = RegExp(r'\d+').allMatches(raw.toString());
    if (digits.isEmpty) return null;
    final values = digits.map((m) => int.tryParse(m.group(0) ?? '') ?? 0).where((v) => v > 1000);
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a > b ? a : b);
  }

  static String _keywordLabel(String kw) => switch (kw.trim()) {
        'ai' => 'Interest in AI',
        'it' => 'Interest in IT',
        _ => 'Interest in ${kw[0].toUpperCase()}${kw.substring(1)}',
      };

  static String _justification(
    CollegeDetail college,
    List<String> reasons,
    Map<String, dynamic> answers,
  ) {
    final vision = answers['q11_career_vision']?.toString().trim();
    final reasonText = reasons.isNotEmpty
        ? reasons.take(2).join(' and ')
        : 'your survey profile';
    final employment = college.employmentRate;
    final admission = college.admissionMinGrade;

    final buf = StringBuffer(
      '${college.shortName ?? college.nameEn} matches $reasonText. ',
    );
    if (vision != null && vision.isNotEmpty && vision.length > 3) {
      buf.write(
        'Your career vision (“${vision.length > 60 ? '${vision.substring(0, 57)}...' : vision}”) '
        'aligns with this college\'s programs. ',
      );
    }
    buf.write(
      'Employment rate is about $employment% at AASTMT',
    );
    if (admission != null) {
      buf.write(', with a typical admission threshold near $admission%.');
    } else {
      buf.write('.');
    }
    return buf.toString();
  }

  static List<RecommendationResult> _defaultTopThree() {
    return const [
      RecommendationResult(
        collegeId: 'EG-AASTMT-CIT',
        collegeName: 'College of Computing and Information Technology',
        confidencePct: 85,
        justification:
            'Based on general demand in Egypt, Computing & IT offers strong graduate outcomes and broad program choices.',
        topPrograms: ['Software Engineering', 'Data Science', 'Cybersecurity'],
      ),
      RecommendationResult(
        collegeId: 'EG-AASTMT-COE',
        collegeName: 'College of Engineering and Technology',
        confidencePct: 78,
        justification:
            'Engineering remains a top pathway for students with strong math and science foundations.',
        topPrograms: ['Computer Engineering', 'Mechatronics', 'Civil Engineering'],
      ),
      RecommendationResult(
        collegeId: 'EG-AASTMT-CMT',
        collegeName: 'College of Management and Technology',
        confidencePct: 72,
        justification:
            'Management & Technology suits students interested in business leadership and industry roles.',
        topPrograms: ['Business Administration', 'International Business'],
      ),
    ];
  }
}
