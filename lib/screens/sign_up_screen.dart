import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import '../app_locale.dart';
import '../constants/index.dart';
import '../l10n/app_localizations.dart';
import '../utils/profile_avatar_storage.dart';
import '../utils/validators.dart';
import '../widgets/blob_header.dart';
import '../widgets/form_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _schoolCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _dobDisplayCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  DateTime? _dob;
  String _preferredLanguage = 'en';

  /// Full international number from [IntlPhoneField] (e.g. `+201234567890`) for sign-up API.
  String _e164Phone = '';

  /// Preview bytes for [Image.memory]; kept in sync with profile [FormField] value.
  Uint8List? _profilePhotoBytes;

  String? _gender;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _passCtrl.addListener(_onPasswordChanged);
  }

  void _onPasswordChanged() => setState(() {});

  @override
  void dispose() {
    _passCtrl.removeListener(_onPasswordChanged);
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    _schoolCtrl.dispose();
    _cityCtrl.dispose();
    _dobDisplayCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final lastAllowed = DateTime(now.year - 14, now.month, now.day);
    final firstAllowed = DateTime(now.year - 26, now.month, now.day);
    final initial = _dob ?? DateTime(now.year - 17, 6, 15);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstAllowed)
          ? firstAllowed
          : (initial.isAfter(lastAllowed) ? lastAllowed : initial),
      firstDate: firstAllowed,
      lastDate: lastAllowed,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _dob = picked;
        _dobDisplayCtrl.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  Future<void> _pickProfilePhoto(
    FormFieldState<XFile?> field,
    ImageSource source,
  ) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (!mounted) return;
      if (file != null) {
        final bytes = await file.readAsBytes();
        setState(() {
          _profilePhotoBytes = bytes;
          field.didChange(file);
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!.photoPickError)),
        );
      }
    }
  }

  Future<void> _openProfilePhotoSheet(FormFieldState<XFile?> field) async {
    final hasPhoto = field.value != null;
    final choice = await showModalBottomSheet<_PhotoAction>(
      context: context,
      backgroundColor: AppColors.bgWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final ls = AppLocalizations.of(ctx)!;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(ls.chooseFromGallery),
                  onTap: () => Navigator.pop(ctx, _PhotoAction.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: Text(ls.takePhoto),
                  onTap: () => Navigator.pop(ctx, _PhotoAction.camera),
                ),
                if (hasPhoto)
                  ListTile(
                    leading:
                        Icon(Icons.delete_outline, color: Colors.red.shade700),
                    title: Text(
                      ls.removePhoto,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                    onTap: () => Navigator.pop(ctx, _PhotoAction.remove),
                  ),
                ListTile(
                  leading: const Icon(Icons.close),
                  title: Text(ls.cancel),
                  onTap: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || choice == null) return;

    switch (choice) {
      case _PhotoAction.gallery:
        await _pickProfilePhoto(field, ImageSource.gallery);
      case _PhotoAction.camera:
        await _pickProfilePhoto(field, ImageSource.camera);
      case _PhotoAction.remove:
        setState(() {
          _profilePhotoBytes = null;
          field.didChange(null);
        });
    }
  }

  Future<void> _onNext() async {
    final l10n = AppLocalizations.of(context)!;
    final form = _formKey.currentState!;
    if (!form.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.fixValidationErrors)),
      );
      return;
    }

    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );

      final user = credential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'unknown',
          message: l10n.signUpCreateFailed,
        );
      }

      await user.updateDisplayName(_nameCtrl.text.trim());

      String? photoUrl;
      if (_profilePhotoBytes != null) {
        try {
          photoUrl = await ProfileAvatarStorage.uploadJpeg(
            _profilePhotoBytes!,
            user.uid,
          );
          await user.updatePhotoURL(photoUrl);
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.accountCreatedPhotoUploadFailed),
              ),
            );
          }
        }
      }

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': _emailCtrl.text.trim(),
        'fullName': _nameCtrl.text.trim(),
        'phone': _e164Phone.trim(),
        'school': _schoolCtrl.text.trim(),
        'city': _cityCtrl.text.trim(),
        'dateOfBirth': _dob?.toIso8601String(),
        'preferredLanguage': _preferredLanguage,
        'locale': _preferredLanguage,
        'gender': _gender,
        'hasProfilePhoto': photoUrl != null,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'role': 'student',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      pathifyLocale.value = Locale(_preferredLanguage);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.accountCreated)),
      );
      context.go('/home');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String message = l10n.signupFailedGeneric;
      if (e.code == 'email-already-in-use') {
        message = l10n.signupEmailInUse;
      } else if (e.code == 'invalid-email') {
        message = l10n.loginInvalidEmailCredential;
      } else if (e.code == 'weak-password') {
        message = l10n.signupWeakPassword;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.signupGenericError)),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BlobHeader(heightFactor: 0.30),
            Transform.translate(
              offset: const Offset(0, -18),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingLarge,
                ),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        l10n.signUp,
                        style: const TextStyle(
                          fontSize: AppDimensions.textTitle,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                    FormField<XFile?>(
                      initialValue: null,
                      autovalidateMode: AutovalidateMode.disabled,
                      validator: (_) => null,
                        builder: (field) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                l10n.profilePhotoLabel,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.profilePhotoHint,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Center(
                                child: GestureDetector(
                                  onTap: () => _openProfilePhotoSheet(field),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      CircleAvatar(
                                        radius: 52,
                                        backgroundColor: AppColors.bgLightGrey,
                                        backgroundImage: _profilePhotoBytes !=
                                                null
                                            ? MemoryImage(_profilePhotoBytes!)
                                            : null,
                                        child: _profilePhotoBytes == null
                                            ? Icon(
                                                Icons.add_a_photo_outlined,
                                                size: 44,
                                                color: AppColors.textPrimary
                                                    .withValues(alpha: 0.35),
                                              )
                                            : null,
                                      ),
                                      Positioned(
                                        right: -2,
                                        bottom: -2,
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (field.hasError) ...[
                                const SizedBox(height: 8),
                                Text(
                                  field.errorText!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.errorRed,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      RoundedField(
                        hint: l10n.emailLabel,
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => Validators.validateEmail(l10n, v),
                      ),
                      const SizedBox(height: 14),
                      RoundedField(
                        hint: l10n.fullName,
                        controller: _nameCtrl,
                        validator: (v) => Validators.validateName(l10n, v),
                      ),
                      const SizedBox(height: 14),
                      FormField<String>(
                        initialValue: '',
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (_) => Validators.validateSignUpPhone(
                          l10n,
                          nationalDigits: _phoneCtrl.text,
                          completeInternational: _e164Phone,
                        ),
                        builder: (field) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              IntlPhoneField(
                                controller: _phoneCtrl,
                                initialCountryCode: 'EG',
                                languageCode:
                                    Localizations.localeOf(context).languageCode,
                                disableLengthCheck: true,
                                autovalidateMode: AutovalidateMode.disabled,
                                invalidNumberMessage: l10n.phoneInvalid,
                                flagsButtonPadding:
                                    const EdgeInsets.only(left: 10, right: 4),
                                dropdownIconPosition: IconPosition.trailing,
                                dropdownIcon: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Colors.grey.shade600,
                                  size: AppDimensions.iconSmall,
                                ),
                                dropdownDecoration: BoxDecoration(
                                  color: AppColors.bgLightGrey,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                dropdownTextStyle: const TextStyle(
                                  fontSize: AppDimensions.textBody,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                                pickerDialogStyle: PickerDialogStyle(
                                  backgroundColor: AppColors.bgWhite,
                                  searchFieldCursorColor: AppColors.primary,
                                  searchFieldInputDecoration: InputDecoration(
                                    hintText: l10n.searchCountryOrCode,
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: Colors.grey.shade600,
                                    ),
                                    filled: true,
                                    fillColor: AppColors.bgLightGrey,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: AppColors.primary,
                                        width: 1.5,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                  ),
                                  countryNameStyle: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.textPrimary,
                                  ),
                                  countryCodeStyle: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                decoration: InputDecoration(
                                  hintText: l10n.phoneNationalHint,
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14,
                                  ),
                                  filled: true,
                                  fillColor: AppColors.bgLightGrey,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusLarge,
                                    ),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusLarge,
                                    ),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusLarge,
                                    ),
                                    borderSide: const BorderSide(
                                      color: AppColors.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusLarge,
                                    ),
                                    borderSide: const BorderSide(
                                      color: AppColors.errorRed,
                                      width: 1.2,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusLarge,
                                    ),
                                    borderSide: const BorderSide(
                                      color: AppColors.errorRed,
                                      width: 1.5,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 16,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: AppDimensions.textBody,
                                  color: AppColors.textPrimary,
                                ),
                                onChanged: (phone) {
                                  _e164Phone = phone.completeNumber;
                                  field.didChange(phone.number);
                                },
                              ),
                              if (field.hasError)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 6, left: 4),
                                  child: Text(
                                    field.errorText!,
                                    style: const TextStyle(
                                      color: AppColors.errorRed,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      RoundedField(
                        hint: l10n.schoolName,
                        controller: _schoolCtrl,
                        validator: (v) => Validators.validateSchool(l10n, v),
                      ),
                      const SizedBox(height: 14),
                      RoundedField(
                        hint: l10n.city,
                        controller: _cityCtrl,
                        validator: (v) => Validators.validateCity(l10n, v),
                      ),
                      const SizedBox(height: 14),
                      RoundedField(
                        hint: l10n.dateOfBirth,
                        controller: _dobDisplayCtrl,
                        readOnly: true,
                        onTap: _pickDob,
                        validator: (_) =>
                            Validators.validateStudentDob(l10n, _dob),
                      ),
                      const SizedBox(height: 14),
                      RoundedDropdownFormField<String>(
                        hint: l10n.preferredLanguage,
                        value: _preferredLanguage,
                        items: [
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(l10n.english),
                          ),
                          DropdownMenuItem(
                            value: 'ar',
                            child: Text(l10n.arabic),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _preferredLanguage = v);
                          }
                        },
                        validator: (v) =>
                            Validators.validatePreferredLanguage(l10n, v),
                      ),
                      const SizedBox(height: 18),
                      RoundedDropdownFormField<String?>(
                        hint: l10n.genderLabel,
                        value: _gender,
                        items: [
                          DropdownMenuItem<String?>(
                            value: 'male',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.male_rounded,
                                  size: 22,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Text(l10n.genderMale),
                              ],
                            ),
                          ),
                          DropdownMenuItem<String?>(
                            value: 'female',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.female_rounded,
                                  size: 22,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Text(l10n.genderFemale),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _gender = v),
                        validator: (v) =>
                            v == null ? l10n.genderRequired : null,
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.createPassword,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            RoundedField(
                              hint: l10n.passwordHintSignUp,
                              controller: _passCtrl,
                              isPassword: true,
                              validator: (v) => Validators.validatePassword(
                                l10n,
                                v,
                                isSignUp: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _PasswordRuleRow(
                              label: l10n.passwordRuleLength,
                              satisfied: Validators.signUpPasswordHasMinLength(
                                _passCtrl.text,
                              ),
                            ),
                            _PasswordRuleRow(
                              label: l10n.passwordRuleUppercase,
                              satisfied: Validators.signUpPasswordHasUppercase(
                                _passCtrl.text,
                              ),
                            ),
                            _PasswordRuleRow(
                              label: l10n.passwordRuleSpecial,
                              satisfied:
                                  Validators.signUpPasswordHasSpecialCharacter(
                                _passCtrl.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      RoundedField(
                        hint: l10n.confirmPassword,
                        controller: _confirmPassCtrl,
                        isPassword: true,
                        validator: (v) => Validators.validateConfirmPassword(
                              l10n,
                              v,
                              _passCtrl.text,
                            ),
                      ),
                      const SizedBox(height: 28),
                      PrimaryButton(
                        label: _isSubmitting ? l10n.creatingAccount : l10n.next,
                        onPressed: _isSubmitting ? () {} : () => _onNext(),
                      ),
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/welcome');
                          }
                        },
                        child: Text(
                          l10n.cancel,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _PhotoAction { gallery, camera, remove }

class _PasswordRuleRow extends StatelessWidget {
  const _PasswordRuleRow({
    required this.label,
    required this.satisfied,
  });

  final String label;
  final bool satisfied;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            satisfied ? Icons.check_circle : Icons.circle_outlined,
            size: 20,
            color: satisfied ? AppColors.successGreen : Colors.grey.shade400,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                height: 1.25,
                color:
                    satisfied ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: satisfied ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
