import 'models/survey_question.dart';

/// All 21 questions (matches product mockups).
abstract final class SurveyQuestions {
  SurveyQuestions._();

  static const List<SurveyQuestion> all = [
    SurveyQuestion(
      id: 'q01_full_name',
      title: 'Write down your name (first and last name)',
      kind: SurveyQuestionKind.text,
      maxChars: 120,
    ),
    SurveyQuestion(
      id: 'q02_age',
      title: 'Write down your age',
      kind: SurveyQuestionKind.text,
      maxChars: 10,
      keyboardDigits: true,
    ),
    SurveyQuestion(
      id: 'q03_gender',
      title: 'What is your gender?',
      kind: SurveyQuestionKind.single,
      choices: ['Female', 'Male'],
    ),
    SurveyQuestion(
      id: 'q04_academic_level',
      title: 'What is your current academic level?',
      kind: SurveyQuestionKind.single,
      choices: ['High school', 'Graduate', 'Others'],
    ),
    SurveyQuestion(
      id: 'q05_gpa',
      title: 'Write down your current GPA / average grade',
      kind: SurveyQuestionKind.text,
      maxChars: 80,
      keyboardDecimal: true,
    ),
    SurveyQuestion(
      id: 'q06_subjects_prefer',
      title: 'Which subjects do you prefer? (select all that apply)',
      kind: SurveyQuestionKind.multi,
      choices: [
        'Mathematics',
        'Physics',
        'Chemistry',
        'Biology',
        'Computer science',
        'Economics',
        'Languages',
        'Social sciences',
        'Arts',
        'Others',
      ],
    ),
    SurveyQuestion(
      id: 'q07_learning_style',
      title: 'What is your preferred learning style? (I learn best through)',
      kind: SurveyQuestionKind.single,
      choices: [
        'Reading and writing',
        'Visual aids (charts, videos, diagrams)',
        'Practical experience',
        'Group discussions',
        'Others',
      ],
    ),
    SurveyQuestion(
      id: 'q08_strongest_skills',
      title: 'Write down your strongest academic skills',
      kind: SurveyQuestionKind.text,
    ),
    SurveyQuestion(
      id: 'q09_challenging_subjects',
      title: 'Write down the subjects you find most challenging',
      kind: SurveyQuestionKind.text,
    ),
    SurveyQuestion(
      id: 'q10_hobbies',
      title:
          'What are your hobbies or activities you enjoy? (select all that apply)',
      kind: SurveyQuestionKind.multi,
      choices: [
        'Sports',
        'Music',
        'Arts',
        'Reading',
        'Writing',
        'Programming / Technology',
        'Entrepreneurship',
        'Volunteering / Community work',
        'Others',
      ],
    ),
    SurveyQuestion(
      id: 'q11_career_vision',
      title: 'Write down the type of career you envision for yourself',
      kind: SurveyQuestionKind.text,
    ),
    SurveyQuestion(
      id: 'q12_interest_area',
      title: 'What are you more interested in?',
      kind: SurveyQuestionKind.single,
      choices: [
        'Research / Academics',
        'Industry / Corporate',
        'Creative fields',
        'Public service',
        'Others',
      ],
    ),
    SurveyQuestion(
      id: 'q13_self_description',
      title: 'How would you describe yourself? (select all that apply)',
      kind: SurveyQuestionKind.multi,
      choices: [
        'Analytical',
        'Creative',
        'Sociable / People oriented',
        'Detail oriented',
        'Leadership oriented',
        'Risk taker',
        'Organized',
        'Athletic',
        'Others',
      ],
    ),
    SurveyQuestion(
      id: 'q14_location_pref',
      title: 'Location preferences',
      kind: SurveyQuestionKind.single,
      choices: [
        'In your city',
        'Within Egypt but outside your city',
      ],
    ),
    SurveyQuestion(
      id: 'q15_tuition_budget',
      title: 'Write down your approximate budget for tuition per year',
      kind: SurveyQuestionKind.text,
      maxChars: 120,
      keyboardDigits: true,
    ),
    SurveyQuestion(
      id: 'q16_scholarship',
      title: 'Would scholarship influence your choice?',
      kind: SurveyQuestionKind.single,
      choices: ['Yes', 'No'],
    ),
    SurveyQuestion(
      id: 'q17_language',
      title: 'Which language do you prefer for your studies?',
      kind: SurveyQuestionKind.single,
      choices: ['Arabic', 'English', 'Others'],
    ),
    SurveyQuestion(
      id: 'q18_campus_env',
      title:
          'What type of campus environment do you prefer? (select all that apply)',
      kind: SurveyQuestionKind.multi,
      choices: [
        'Urban / City',
        'Coastal / Seaside',
        'Suburban',
        'Modern facilities',
        'Green / Nature focused',
      ],
    ),
    SurveyQuestion(
      id: 'q19_workload',
      title: 'How do you handle workload?',
      kind: SurveyQuestionKind.single,
      choices: [
        'I enjoy challenging courses',
        'I prefer a balanced workload',
        'I prefer lighter courses',
      ],
    ),
    SurveyQuestion(
      id: 'q20_major_motivation',
      title:
          'What motivates you most when choosing a major? (select all that apply)',
      kind: SurveyQuestionKind.multi,
      choices: [
        'Passion / Interest',
        'Future jobs',
        'Prestige of the university',
        'Family expectations',
        'Others',
      ],
    ),
    SurveyQuestion(
      id: 'q21_clubs',
      title:
          'Are you interested in participating in clubs and competitions?',
      kind: SurveyQuestionKind.single,
      choices: ['Yes', 'No'],
    ),
  ];

  static int get totalCount => all.length;

  /// Shape stored under Firestore `surveys/{docId}.questions`.
  static List<Map<String, dynamic>> toFirestoreQuestionMaps() {
    return all
        .map(
          (q) => <String, dynamic>{
            'id': q.id,
            'title': q.title,
            'kind': q.kind.name,
            if (q.choices != null) 'choices': q.choices,
            'maxChars': q.maxChars,
            'keyboardDigits': q.keyboardDigits,
            'keyboardDecimal': q.keyboardDecimal,
          },
        )
        .toList();
  }
}
