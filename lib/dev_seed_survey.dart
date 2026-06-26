import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import 'data/survey_questions.dart';
import 'data/survey_repository.dart';
import 'firebase_options.dart';

/// Writes the bundled survey template to Firestore `surveys/pathify_placement_v1`.
///
/// Run: `flutter run -t lib/dev_seed_survey.dart -d chrome` (or Android, etc.).
/// Quit the process with `q` when you see the success line in the console.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final db = FirebaseFirestore.instance;
  await db.collection('surveys').doc(SurveyRepository.activeSurveyDocId).set(
    {
      'schemaVersion': 1,
      'title': 'Pathify placement survey',
      'description':
          'Student intake questionnaire for faculty matching (21 steps).',
      'helperText':
          'Please complete this survey so we can learn more about you and help match you with the faculty that suits you best.',
      'questionCount': SurveyQuestions.totalCount,
      'questions': SurveyQuestions.toFirestoreQuestionMaps(),
      'updatedAt': FieldValue.serverTimestamp(),
    },
    SetOptions(merge: true),
  );

  // ignore: avoid_print
  print(
    'Done: wrote surveys/${SurveyRepository.activeSurveyDocId} '
    '(${SurveyQuestions.totalCount} questions). ',
  );
  // ignore: avoid_print
  print('Quit with `q` in this terminal (exit() is not supported on web).');
}
