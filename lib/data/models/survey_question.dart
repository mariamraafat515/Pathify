enum SurveyQuestionKind { text, single, multi }

/// One step in the Pathify placement survey (persisted on `users/{uid}`).
class SurveyQuestion {
  const SurveyQuestion({
    required this.id,
    required this.title,
    required this.kind,
    this.choices,
    this.maxChars = 500,
    this.keyboardDigits = false,
    this.keyboardDecimal = false,
  });

  final String id;
  final String title;
  final SurveyQuestionKind kind;
  final List<String>? choices;
  final int maxChars;
  /// Whole numbers only (e.g. age, budget).
  final bool keyboardDigits;
  /// Allows one decimal point (e.g. GPA). UI treats this separately from [keyboardDigits].
  final bool keyboardDecimal;

  bool get isText => kind == SurveyQuestionKind.text;

  bool get usesNumericKeyboard => keyboardDigits || keyboardDecimal;
}
