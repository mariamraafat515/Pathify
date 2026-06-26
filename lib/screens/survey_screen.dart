import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../data/models/survey_question.dart';
import '../data/survey_repository.dart';
import '../l10n/app_localizations.dart';
import '../widgets/blob_header.dart';

const String _kArabAcademyLogoAsset = 'assets/images/arab academy logo.png';

/// Limits input to one '.' for decimal fields.
class _SingleDecimalFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final t = newValue.text;
    if (t.isEmpty) return newValue;
    if (t.split('.').length > 2) return oldValue;
    return newValue;
  }
}

/// Full-screen survey. Loads steps from Firestore [surveys/pathify_placement_v1]
/// (see [SurveyRepository.loadActiveSurveyQuestions]); falls back to bundled
/// questions if missing. Answers and resume step persist on [users/{uid}].
class SurveyScreen extends StatefulWidget {
  const SurveyScreen({super.key});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  final TextEditingController _textCtrl = TextEditingController();
  List<SurveyQuestion> _questions = [];
  String? _helperText;

  bool _loading = true;
  bool _saving = false;
  Map<String, dynamic> _answers = {};
  int _index = 0;

  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final u = _user;
    if (u == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final survey = await SurveyRepository.loadActiveSurveyForUi();
      final progress = await SurveyRepository.loadProgress(u.uid);
      if (!mounted) return;
      setState(() {
        _questions = survey.questions;
        _helperText = survey.helperText;
        _answers = Map<String, dynamic>.from(progress.answers);
        final last = _questions.isEmpty ? 0 : _questions.length - 1;
        _index = progress.step.clamp(0, last);
        _loading = false;
      });
      _syncTextField();
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  SurveyQuestion get _q => _questions[_index];

  void _syncTextField() {
    final q = _q;
    if (!q.isText) return;
    final v = _answers[q.id];
    _textCtrl.text = v is String ? v : '';
  }

  void _persistTextAnswer() {
    final q = _q;
    if (!q.isText) return;
    _answers[q.id] = _textCtrl.text.trim();
  }

  bool _validateTextAnswer(SurveyQuestion q, String t, AppLocalizations l10n) {
    if (t.isEmpty) {
      _toast(l10n.surveyAnswerRequired);
      return false;
    }
    if (t.length > q.maxChars) {
      _toast(l10n.surveyMaxChars(q.maxChars));
      return false;
    }
    if (q.keyboardDigits) {
      if (!RegExp(r'^\d+$').hasMatch(t)) {
        _toast(l10n.surveyNumbersOnly);
        return false;
      }
      if (q.id == 'q02_age') {
        final n = int.tryParse(t);
        if (n == null || n < 10 || n > 120) {
          _toast(l10n.surveyAgeRealistic);
          return false;
        }
      } else if (q.id == 'q15_tuition_budget') {
        final n = int.tryParse(t);
        if (n == null || n <= 0) {
          _toast(l10n.surveyBudgetPositive);
          return false;
        }
      }
    } else if (q.keyboardDecimal) {
      if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(t)) {
        _toast(l10n.surveyValidDecimal);
        return false;
      }
      final n = double.tryParse(t);
      if (n == null || n < 0 || n > 100) {
        _toast(l10n.surveyGradeRange);
        return false;
      }
    }
    return true;
  }

  bool _validateCurrent(AppLocalizations l10n) {
    final q = _q;
    switch (q.kind) {
      case SurveyQuestionKind.text:
        final t = _textCtrl.text.trim();
        if (!_validateTextAnswer(q, t, l10n)) return false;
        _answers[q.id] = t;
        return true;
      case SurveyQuestionKind.single:
        final v = _answers[q.id]?.toString();
        if (v == null || v.isEmpty) {
          _toast(l10n.surveySelectOption);
          return false;
        }
        final choices = q.choices;
        if (choices != null && !choices.contains(v)) {
          _toast(l10n.surveySelectListedSingle);
          return false;
        }
        return true;
      case SurveyQuestionKind.multi:
        final raw = _answers[q.id];
        if (raw is! List || raw.isEmpty) {
          _toast(l10n.surveySelectMulti);
          return false;
        }
        final choices = q.choices;
        if (choices != null) {
          for (final e in raw) {
            final s = e.toString();
            if (!choices.contains(s)) {
              _toast(l10n.surveyOnlyListedMulti);
              return false;
            }
          }
        }
        return true;
    }
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _persistProgress({
    required int resumeStep,
    required bool markCompleted,
  }) async {
    final u = _user;
    if (u == null) return;
    setState(() => _saving = true);
    try {
      final stepCap = _questions.isEmpty ? 0 : _questions.length - 1;
      await SurveyRepository.saveProgress(
        uid: u.uid,
        answers: Map<String, dynamic>.from(_answers),
        currentStep: resumeStep.clamp(0, stepCap),
        markCompleted: markCompleted,
      );
    } catch (_) {
      if (mounted) {
        _toast(AppLocalizations.of(context)!.surveySaveError);
      }
      rethrow;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _onNext() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_validateCurrent(l10n)) return;
    _persistTextAnswer();

    final last = _index >= _questions.length - 1;
    try {
      if (last) {
        await _persistProgress(resumeStep: _index, markCompleted: true);
        if (!mounted) return;
        final u = _user;
        if (u != null) {
          context.pushReplacement(
            '/recommendations',
            extra: {
              'uid': u.uid,
              'answers': Map<String, dynamic>.from(_answers),
            },
          );
        } else {
          context.pop();
        }
      } else {
        await _persistProgress(resumeStep: _index + 1, markCompleted: false);
        if (!mounted) return;
        setState(() {
          _index += 1;
        });
        _syncTextField();
      }
    } catch (_) {}
  }

  Future<void> _onPrevious() async {
    if (_index <= 0) return;
    _persistTextAnswer();
    try {
      await _persistProgress(resumeStep: _index - 1, markCompleted: false);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _index -= 1;
    });
    _syncTextField();
  }

  void _toggleMulti(String option) {
    final q = _q;
    final raw = _answers[q.id];
    final list = List<String>.from(
      raw is List ? raw.map((e) => e.toString()).toList() : <String>[],
    );
    if (list.contains(option)) {
      list.remove(option);
    } else {
      list.add(option);
    }
    setState(() => _answers[q.id] = list);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = _user;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final name = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (user.email?.split('@').first ?? l10n.student);
    final photoUrl = user.photoURL;
    final initial = name.isNotEmpty
        ? String.fromCharCode(name.runes.first).toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BlobHeader(heightFactor: 0.26),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: AppColors.textPrimary,
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 4),
                _MiniAvatar(
                  photoUrl: photoUrl,
                  initial: initial,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0D1B3E),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 20, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  l10n.surveyTitle,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    color: AppColors.primary,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 14),
                Flexible(
                  child: Image.asset(
                    _kArabAcademyLogoAsset,
                    height: 44,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                    // Keep original PNG alpha exactly as exported.
                    filterQuality: FilterQuality.none,
                    isAntiAlias: true,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: _SurveyCard(
                      index: _index,
                      total: _questions.length,
                      question: _q,
                      helperText: _helperText ?? l10n.surveyIntro,
                      textController: _textCtrl,
                      answers: _answers,
                      saving: _saving,
                      onPrevious: _index > 0 ? _onPrevious : null,
                      onNext: _onNext,
                      onToggleMulti: _toggleMulti,
                      onSelectSingle: (opt) {
                        setState(() => _answers[_q.id] = opt);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar({
    required this.photoUrl,
    required this.initial,
  });

  final String? photoUrl;
  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE0E5EF)),
      ),
      child: ClipOval(
        child: photoUrl != null && photoUrl!.isNotEmpty
            ? Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _MiniFallback(initial: initial),
              )
            : _MiniFallback(initial: initial),
      ),
    );
  }
}

class _MiniFallback extends StatelessWidget {
  const _MiniFallback({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.15),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
          fontSize: 16,
        ),
      ),
    );
  }
}

class _SurveyCard extends StatelessWidget {
  const _SurveyCard({
    required this.index,
    required this.total,
    required this.question,
    required this.helperText,
    required this.textController,
    required this.answers,
    required this.saving,
    required this.onPrevious,
    required this.onNext,
    required this.onToggleMulti,
    required this.onSelectSingle,
  });

  final int index;
  final int total;
  final SurveyQuestion question;
  final String helperText;
  final TextEditingController textController;
  final Map<String, dynamic> answers;
  final bool saving;
  final Future<void> Function()? onPrevious;
  final VoidCallback onNext;
  final void Function(String option) onToggleMulti;
  final void Function(String option) onSelectSingle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progress = (index + 1) / total;
    final isLast = index == total - 1;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.surveyQuestionProgress(index + 1, total),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: AppColors.bgLightGrey,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D1B3E),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    helperText,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _QuestionBody(
                    question: question,
                    textController: textController,
                    answers: answers,
                    onToggleMulti: onToggleMulti,
                    onSelectSingle: onSelectSingle,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: saving || onPrevious == null
                        ? null
                        : () {
                            onPrevious!();
                          },
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: Text(l10n.surveyPrevious),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 1.4),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: saving ? null : onNext,
                    icon: saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                    label: Text(
                      isLast ? l10n.surveySubmit : l10n.next,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionBody extends StatelessWidget {
  const _QuestionBody({
    required this.question,
    required this.textController,
    required this.answers,
    required this.onToggleMulti,
    required this.onSelectSingle,
  });

  final SurveyQuestion question;
  final TextEditingController textController;
  final Map<String, dynamic> answers;
  final void Function(String option) onToggleMulti;
  final void Function(String option) onSelectSingle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (question.kind) {
      case SurveyQuestionKind.text:
        return ValueListenableBuilder<TextEditingValue>(
          valueListenable: textController,
          builder: (context, value, _) {
            final len = value.text.length;
            final numeric = question.usesNumericKeyboard;
            final TextInputType keyboardType;
            final List<TextInputFormatter>? formatters;
            if (question.keyboardDecimal) {
              keyboardType =
                  const TextInputType.numberWithOptions(decimal: true, signed: false);
              formatters = [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                _SingleDecimalFormatter(),
              ];
            } else if (question.keyboardDigits) {
              keyboardType = TextInputType.number;
              formatters = [FilteringTextInputFormatter.digitsOnly];
            } else {
              keyboardType = TextInputType.multiline;
              formatters = null;
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextField(
                  controller: textController,
                  maxLines: numeric ? 1 : 6,
                  maxLength: question.maxChars,
                  keyboardType: keyboardType,
                  textInputAction: numeric ? TextInputAction.done : TextInputAction.newline,
                  buildCounter:
                      (_, {required currentLength, required isFocused, maxLength}) =>
                          null,
                  inputFormatters: formatters,
                  decoration: InputDecoration(
                    hintText: l10n.surveyAnswerHint,
                    hintStyle:
                        TextStyle(color: Colors.grey.shade500, fontSize: 14),
                    filled: true,
                    fillColor: AppColors.bgLightGrey,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.surveyCharCount('$len', '${question.maxChars}'),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            );
          },
        );
      case SurveyQuestionKind.single:
        final selected = answers[question.id]?.toString();
        return Column(
          children: question.choices!.map((opt) {
            final on = selected == opt;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onSelectSingle(opt),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: on
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : AppColors.bgLightGrey,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: on ? AppColors.primary : Colors.transparent,
                        width: 1.6,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            on ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: on ? AppColors.primary : Colors.grey.shade500,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              opt,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: on ? AppColors.primary : const Color(0xFF0D1B3E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      case SurveyQuestionKind.multi:
        final raw = answers[question.id];
        final chosen = raw is List
            ? raw.map((e) => e.toString()).toSet()
            : <String>{};
        return Column(
          children: question.choices!.map((opt) {
            final on = chosen.contains(opt);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onToggleMulti(opt),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: on
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : AppColors.bgLightGrey,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: on ? AppColors.primary : Colors.transparent,
                        width: 1.6,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            on ? Icons.check_box : Icons.check_box_outline_blank,
                            color: on ? AppColors.primary : Colors.grey.shade500,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              opt,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: on ? AppColors.primary : const Color(0xFF0D1B3E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
    }
  }
}
