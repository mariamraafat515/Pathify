import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/survey_question.dart';
import 'survey_questions.dart';

/// Survey template in Firestore `surveys` / document [activeSurveyDocId].
/// Answers still live on the signed-in user's document in the `users` collection.
abstract final class SurveyRepository {
  SurveyRepository._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Active survey definition document (seed via `lib/dev_seed_survey.dart`).
  static const String activeSurveyDocId = 'pathify_placement_v1';

  static const String _answersField = 'surveyAnswers';
  static const String _stepField = 'surveyCurrentStep';
  static const String _updatedField = 'surveyUpdatedAt';
  static const String _completedField = 'surveyCompletedAt';

  /// Normalizes Firestore map values (e.g. dynamic lists to [List] of [String]).
  static Map<String, dynamic> normalizeAnswers(Map<String, dynamic>? raw) {
    if (raw == null || raw.isEmpty) return {};
    final out = <String, dynamic>{};
    raw.forEach((key, value) {
      if (value is List) {
        out[key] = value.map((e) => e.toString()).toList();
      } else if (value != null) {
        out[key] = value.toString();
      }
    });
    return out;
  }

  static SurveyQuestionKind? _parseKind(String? s) {
    switch (s) {
      case 'text':
        return SurveyQuestionKind.text;
      case 'single':
        return SurveyQuestionKind.single;
      case 'multi':
        return SurveyQuestionKind.multi;
      default:
        return null;
    }
  }

  static List<SurveyQuestion> _parseQuestionList(dynamic raw) {
    if (raw is! List) return [];
    final out = <SurveyQuestion>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final id = m['id'] as String?;
      final title = m['title'] as String?;
      final kind = _parseKind(m['kind']?.toString());
      if (id == null || title == null || title.isEmpty || kind == null) {
        continue;
      }
      List<String>? choices;
      final c = m['choices'];
      if (c is List && c.isNotEmpty) {
        choices = c.map((e) => e.toString()).toList();
      }
      if (kind != SurveyQuestionKind.text &&
          (choices == null || choices.isEmpty)) {
        continue;
      }
      final mcRaw = m['maxChars'];
      final maxChars =
          mcRaw is num ? mcRaw.toInt().clamp(1, 2000) : 500;
      final keyboardDigits = m['keyboardDigits'] == true;
      final keyboardDecimal = m['keyboardDecimal'] == true;
      out.add(
        SurveyQuestion(
          id: id,
          title: title,
          kind: kind,
          choices: choices,
          maxChars: maxChars,
          keyboardDigits: keyboardDigits,
          keyboardDecimal: keyboardDecimal,
        ),
      );
    }
    return out;
  }

  /// Loads survey copy and questions in one read. Falls back to bundled data.
  static Future<({
    List<SurveyQuestion> questions,
    String? helperText,
  })> loadActiveSurveyForUi() async {
    try {
      final doc =
          await _db.collection('surveys').doc(activeSurveyDocId).get();
      if (!doc.exists) {
        return (
          questions: List<SurveyQuestion>.from(SurveyQuestions.all),
          helperText: null,
        );
      }
      final data = doc.data();
      if (data == null) {
        return (
          questions: List<SurveyQuestion>.from(SurveyQuestions.all),
          helperText: null,
        );
      }
      final parsed = _parseQuestionList(data['questions']);
      final helperRaw = data['helperText'];
      final helperText = helperRaw is String && helperRaw.trim().isNotEmpty
          ? helperRaw.trim()
          : null;
      return (
        questions: parsed.isEmpty
            ? List<SurveyQuestion>.from(SurveyQuestions.all)
            : parsed,
        helperText: helperText,
      );
    } catch (_) {
      return (
        questions: List<SurveyQuestion>.from(SurveyQuestions.all),
        helperText: null,
      );
    }
  }

  static Future<List<SurveyQuestion>> loadActiveSurveyQuestions() async {
    final r = await loadActiveSurveyForUi();
    return r.questions;
  }

  static Future<({Map<String, dynamic> answers, int step})> loadProgress(
    String uid,
  ) async {
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();
    final raw = data?[_answersField];
    final answers = normalizeAnswers(
      raw is Map<String, dynamic> ? raw : null,
    );
    final stepRaw = data?[_stepField];
    final step = (stepRaw is num ? stepRaw.toInt() : 0).clamp(0, 1 << 20);
    return (answers: answers, step: step);
  }

  static Future<void> saveProgress({
    required String uid,
    required Map<String, dynamic> answers,
    required int currentStep,
    required bool markCompleted,
  }) async {
    await _db.collection('users').doc(uid).set(
      {
        _answersField: answers,
        _stepField: currentStep,
        _updatedField: FieldValue.serverTimestamp(),
        if (markCompleted) _completedField: FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
