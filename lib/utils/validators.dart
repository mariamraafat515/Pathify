import 'package:intl_phone_field/phone_number.dart';

import '../l10n/app_localizations.dart';

class Validators {
  static String? validateEmail(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.emailRequired;
    }
    final regex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
    if (!regex.hasMatch(value.trim())) {
      return l10n.emailInvalid;
    }
    return null;
  }

  /// Sign-up password: ≥8 chars, one uppercase, one special (non-letter, non-digit).
  static bool signUpPasswordHasMinLength(String value) => value.length >= 8;

  static bool signUpPasswordHasUppercase(String value) =>
      RegExp(r'[A-Z]').hasMatch(value);

  static bool signUpPasswordHasSpecialCharacter(String value) {
    final noSpace = value.replaceAll(RegExp(r'\s'), '');
    if (noSpace.isEmpty) return false;
    return RegExp(r'\W').hasMatch(noSpace);
  }

  static bool signUpPasswordMeetsAllRules(String value) {
    return signUpPasswordHasMinLength(value) &&
        signUpPasswordHasUppercase(value) &&
        signUpPasswordHasSpecialCharacter(value);
  }

  static String? validatePassword(
    AppLocalizations l10n,
    String? value, {
    bool isSignUp = false,
  }) {
    if (value == null || value.isEmpty) {
      return l10n.passwordRequired;
    }
    if (!isSignUp) {
      if (value.length < 6) {
        return l10n.passwordTooShort;
      }
      return null;
    }

    if (!signUpPasswordHasMinLength(value)) {
      return l10n.passwordTooShortSignUp;
    }
    if (!signUpPasswordHasUppercase(value)) {
      return l10n.passwordUppercase;
    }
    if (!signUpPasswordHasSpecialCharacter(value)) {
      return l10n.passwordSpecial;
    }
    return null;
  }

  static String? validateConfirmPassword(
    AppLocalizations l10n,
    String? value,
    String passwordValue,
  ) {
    if (value == null || value.isEmpty) {
      return l10n.passwordRequired;
    }
    if (value != passwordValue) {
      return l10n.passwordMismatch;
    }
    return null;
  }

  static String? validateName(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.nameRequired;
    }
    if (value.trim().length < 3) {
      return l10n.nameTooShort;
    }
    return null;
  }

  static String? validatePhone(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.phoneRequired;
    }
    if (!RegExp(r'^[0-9]{7,15}$').hasMatch(value.trim())) {
      return l10n.phoneInvalid;
    }
    return null;
  }

  /// Validates national digits + full international number from [IntlPhoneField].
  static String? validateSignUpPhone(
    AppLocalizations l10n, {
    required String nationalDigits,
    required String completeInternational,
  }) {
    final national = nationalDigits.trim();
    if (national.isEmpty) {
      return l10n.phoneRequired;
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(national)) {
      return l10n.phoneInvalid;
    }
    final raw = completeInternational.trim();
    if (raw.isEmpty || raw == '+') {
      return l10n.phoneInvalid;
    }
    final withPlus = raw.startsWith('+') ? raw : '+$raw';
    try {
      final parsed = PhoneNumber.fromCompleteNumber(completeNumber: withPlus);
      parsed.isValidNumber();
      return null;
    } on NumberTooShortException {
      return l10n.phoneInvalid;
    } on NumberTooLongException {
      return l10n.phoneInvalid;
    } catch (_) {
      return l10n.phoneInvalid;
    }
  }

  static String? validateSchool(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.schoolRequired;
    }
    if (value.trim().length < 2) {
      return l10n.schoolTooShort;
    }
    return null;
  }

  static String? validateCity(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.cityRequired;
    }
    if (value.trim().length < 2) {
      return l10n.cityTooShort;
    }
    return null;
  }

  /// Age roughly appropriate for a high-school / pre-university student (14–26).
  static String? validateStudentDob(AppLocalizations l10n, DateTime? value) {
    if (value == null) {
      return l10n.dobRequired;
    }
    final now = DateTime.now();
    var age = now.year - value.year;
    if (now.month < value.month ||
        (now.month == value.month && now.day < value.day)) {
      age--;
    }
    if (age < 14) {
      return l10n.dobTooYoung;
    }
    if (age > 26) {
      return l10n.dobTooOld;
    }
    return null;
  }

  static String? validatePreferredLanguage(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.languageRequired;
    }
    return null;
  }
}
