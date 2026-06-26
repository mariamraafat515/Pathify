import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_secrets.dart';
import 'gemini_service.dart';
import 'local_explore_data.dart';
import 'svd_recommendation_engine.dart';

/// A single college recommendation (local engine or optional Gemini).
class RecommendationResult {
  final String collegeId;
  final String collegeName;
  final int confidencePct;
  final String justification;
  final List<String> topPrograms;
  final bool isOffline;

  const RecommendationResult({
    required this.collegeId,
    required this.collegeName,
    required this.confidencePct,
    required this.justification,
    required this.topPrograms,
    this.isOffline = false,
  });

  factory RecommendationResult.fromMap(Map<String, dynamic> m,
      {bool isOffline = false}) {
    final rawPrograms = m['topPrograms'];
    final programs = rawPrograms is List
        ? rawPrograms.map((e) => e.toString()).toList()
        : <String>[];
    return RecommendationResult(
      collegeId: (m['collegeId'] as String?) ?? '',
      collegeName: (m['collegeName'] as String?) ?? '',
      confidencePct: (m['confidencePct'] as num?)?.toInt() ?? 0,
      justification: (m['justification'] as String?) ?? '',
      topPrograms: programs,
      isOffline: isOffline,
    );
  }

  Map<String, dynamic> toMap() => {
        'collegeId': collegeId,
        'collegeName': collegeName,
        'confidencePct': confidencePct,
        'justification': justification,
        'topPrograms': topPrograms,
        'isOffline': isOffline,
      };
}

abstract final class RecommendationRepository {
  RecommendationRepository._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Personalised recommendations from survey answers.
  /// Uses the **local engine** by default (no prepaid Gemini credits).
  /// Set [AppSecrets.useLiveGemini] to true to try Gemini when you have API quota.
  static Future<List<RecommendationResult>> getRecommendations({
    required String uid,
    required Map<String, dynamic> answers,
  }) async {
    final safeAnswers = Map<String, dynamic>.from(answers)
      ..remove('q01_full_name');

    final local = await SvdRecommendationEngine.recommend(answers: safeAnswers);

    final tryGemini = AppSecrets.useFirebaseVertexAi ||
        (AppSecrets.useLiveGemini && AppSecrets.geminiApiKey.trim().isNotEmpty);

    if (tryGemini) {
      try {
        final live = await _fetchFromGemini(safeAnswers);
        if (live.isNotEmpty) {
          await _saveToFirestore(uid: uid, results: live);
          return live;
        }
      } catch (_) {
        // Fall through to local survey-based results.
      }
    }

    await _saveToFirestore(uid: uid, results: local);
    return local;
  }

  static Future<List<RecommendationResult>> _fetchFromGemini(
    Map<String, dynamic> safeAnswers,
  ) async {
    final collegeContext = _buildCollegeContext();
    final prompt = '''$_systemInstructions

AVAILABLE COLLEGES:
$collegeContext

STUDENT SURVEY ANSWERS:
${jsonEncode(safeAnswers)}

Respond ONLY with a valid JSON array (no markdown, no explanation outside the array):
[{"collegeId":"...","collegeName":"...","confidencePct":85,"justification":"2-3 sentence explanation tied to the student's specific answers","topPrograms":["Program1","Program2"]}]''';

    final gemini = await GeminiService.generateContent(
      prompt: prompt,
      generationConfig: {
        'temperature': 0.4,
        'maxOutputTokens': 1024,
      },
    );

    if (!gemini.isSuccess) {
      throw Exception('Gemini unavailable: ${gemini.statusCode}');
    }

    return _parseResults(gemini.text!);
  }

  static const String _systemInstructions =
      "You are Pathify's academic recommendation engine for Egyptian high-school students choosing an AASTMT college.\n"
      "Analyze the student's survey answers and rank the top 5 most suitable AASTMT colleges for them.";

  static String _buildCollegeContext() {
    final buf = StringBuffer();
    for (final c in LocalExploreData.aastmtColleges) {
      buf.writeln('• ${c.nameEn} (ID: ${c.id}, shortName: ${c.shortName})');
      buf.writeln('  Programs: ${c.programs.map((p) => p.nameEn).join(', ')}');
      buf.writeln(
        '  Admission min grade: ${c.admissionMinGrade ?? 'N/A'}%',
      );
      buf.writeln(
        '  Tuition: ${c.tuitionEgpPerYear != null ? '${c.tuitionEgpPerYear} EGP/year' : 'N/A'}',
      );
      buf.writeln('  Employment rate: ${c.employmentRate}%');
      buf.writeln('  Description: ${c.description}');
      buf.writeln();
    }
    return buf.toString();
  }

  static List<RecommendationResult> _parseResults(String text) {
    try {
      final start = text.indexOf('[');
      final end = text.lastIndexOf(']');
      if (start == -1 || end == -1 || end <= start) return [];
      final jsonStr = text.substring(start, end + 1);
      final raw = jsonDecode(jsonStr);
      if (raw is! List) return [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map((m) => RecommendationResult.fromMap(m))
          .take(5)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveToFirestore({
    required String uid,
    required List<RecommendationResult> results,
  }) async {
    try {
      await _db.collection('users').doc(uid).set(
        {
          'recommendations': {
            'generatedAt': FieldValue.serverTimestamp(),
            'results': results.map((r) => r.toMap()).toList(),
          },
        },
        SetOptions(merge: true),
      );
    } catch (_) {}
  }
}

