import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Pathify'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'EXPLORE'**
  String get navExplore;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'INSIGHTS'**
  String get navInsights;

  /// No description provided for @navStories.
  ///
  /// In en, this message translates to:
  /// **'STORIES'**
  String get navStories;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'browse'**
  String get browse;

  /// No description provided for @student.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get student;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @letsGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get started'**
  String get letsGetStarted;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'forget password?'**
  String get forgotPassword;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in…'**
  String get loggingIn;

  /// No description provided for @creatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account…'**
  String get creatingAccount;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccount;

  /// No description provided for @homeSignedInTagline.
  ///
  /// In en, this message translates to:
  /// **'Universities, careers, and insights — tailored to you.'**
  String get homeSignedInTagline;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email*'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password*'**
  String get passwordLabel;

  /// No description provided for @createPassword.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get createPassword;

  /// No description provided for @passwordHintSignUp.
  ///
  /// In en, this message translates to:
  /// **'Min 8 chars, 1 uppercase, 1 special'**
  String get passwordHintSignUp;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRuleLength;

  /// No description provided for @passwordRuleUppercase.
  ///
  /// In en, this message translates to:
  /// **'One uppercase letter'**
  String get passwordRuleUppercase;

  /// No description provided for @passwordRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'One special character'**
  String get passwordRuleSpecial;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password*'**
  String get confirmPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name*'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Your number*'**
  String get phoneNumber;

  /// No description provided for @phoneNationalHint.
  ///
  /// In en, this message translates to:
  /// **'National mobile number*'**
  String get phoneNationalHint;

  /// No description provided for @searchCountryOrCode.
  ///
  /// In en, this message translates to:
  /// **'Search country or dial code'**
  String get searchCountryOrCode;

  /// No description provided for @schoolName.
  ///
  /// In en, this message translates to:
  /// **'High school name*'**
  String get schoolName;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City / governorate*'**
  String get city;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth*'**
  String get dateOfBirth;

  /// No description provided for @preferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Preferred app language*'**
  String get preferredLanguage;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender*'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @profilePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get profilePhotoLabel;

  /// No description provided for @profilePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to add from gallery or camera'**
  String get profilePhotoHint;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordTooShortSignUp.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShortSignUp;

  /// No description provided for @passwordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Must contain an uppercase letter'**
  String get passwordUppercase;

  /// No description provided for @passwordSpecial.
  ///
  /// In en, this message translates to:
  /// **'Must contain a special character'**
  String get passwordSpecial;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get nameRequired;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get nameTooShort;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get phoneInvalid;

  /// No description provided for @schoolRequired.
  ///
  /// In en, this message translates to:
  /// **'School name is required'**
  String get schoolRequired;

  /// No description provided for @schoolTooShort.
  ///
  /// In en, this message translates to:
  /// **'School name must be at least 2 characters'**
  String get schoolTooShort;

  /// No description provided for @cityRequired.
  ///
  /// In en, this message translates to:
  /// **'City is required'**
  String get cityRequired;

  /// No description provided for @cityTooShort.
  ///
  /// In en, this message translates to:
  /// **'City must be at least 2 characters'**
  String get cityTooShort;

  /// No description provided for @dobRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select your date of birth'**
  String get dobRequired;

  /// No description provided for @dobTooYoung.
  ///
  /// In en, this message translates to:
  /// **'You must be at least 14 years old'**
  String get dobTooYoung;

  /// No description provided for @dobTooOld.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid student age'**
  String get dobTooOld;

  /// No description provided for @languageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose a language'**
  String get languageRequired;

  /// No description provided for @genderRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select your gender'**
  String get genderRequired;

  /// No description provided for @photoPickError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t access the photo. Check permissions and try again.'**
  String get photoPickError;

  /// No description provided for @fixValidationErrors.
  ///
  /// In en, this message translates to:
  /// **'Please correct the highlighted fields.'**
  String get fixValidationErrors;

  /// No description provided for @loginGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get loginGenericError;

  /// No description provided for @resetEnterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you use for this account first.'**
  String get resetEnterEmailFirst;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent.'**
  String get resetEmailSent;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully.'**
  String get accountCreated;

  /// No description provided for @signUpCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create account. Please try again.'**
  String get signUpCreateFailed;

  /// No description provided for @signupGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get signupGenericError;

  /// No description provided for @signupFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Failed to sign up. Please try again.'**
  String get signupFailedGeneric;

  /// No description provided for @signupEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use. Please log in instead.'**
  String get signupEmailInUse;

  /// No description provided for @signupWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak.'**
  String get signupWeakPassword;

  /// No description provided for @accountCreatedPhotoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Account created, but the profile photo could not be uploaded.'**
  String get accountCreatedPhotoUploadFailed;

  /// No description provided for @authUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full Pathify'**
  String get authUnlockTitle;

  /// No description provided for @authUnlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save favorites, send feedback and access personalised features. You can keep browsing as a guest if you prefer.'**
  String get authUnlockSubtitle;

  /// No description provided for @authContinueGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get authContinueGuest;

  /// No description provided for @authRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Account required'**
  String get authRequiredTitle;

  /// No description provided for @authRequiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'“{feature}” is available for signed-in students. Log in or create a free account to continue.'**
  String authRequiredSubtitle(Object feature);

  /// No description provided for @authNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get authNotNow;

  /// No description provided for @loginFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get loginFailedGeneric;

  /// No description provided for @loginNoUserFound.
  ///
  /// In en, this message translates to:
  /// **'No user found with this email. Please sign up first.'**
  String get loginNoUserFound;

  /// No description provided for @loginWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get loginWrongCredentials;

  /// No description provided for @loginInvalidEmailCredential.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address.'**
  String get loginInvalidEmailCredential;

  /// No description provided for @resetCouldNotSend.
  ///
  /// In en, this message translates to:
  /// **'Could not send reset email. Try again.'**
  String get resetCouldNotSend;

  /// No description provided for @resetNoAccountForEmail.
  ///
  /// In en, this message translates to:
  /// **'No account found for this email.'**
  String get resetNoAccountForEmail;

  /// No description provided for @loginNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'if you don\'t have an account '**
  String get loginNoAccountPrompt;

  /// No description provided for @loginSignUpLink.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get loginSignUpLink;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get goodEvening;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Build Your\nPath'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'— Start Exploring '**
  String get homeHeroSubtitle;

  /// No description provided for @homeHeroTagline.
  ///
  /// In en, this message translates to:
  /// **'Take the first step in building the future\nthat fits you.'**
  String get homeHeroTagline;

  /// No description provided for @homePromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Biggest Online\nPlatform For\nUniversities'**
  String get homePromoTitle;

  /// No description provided for @homeTrustedGuidance.
  ///
  /// In en, this message translates to:
  /// **'Trusted Guidance'**
  String get homeTrustedGuidance;

  /// No description provided for @homeVisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get homeVisionTitle;

  /// No description provided for @homeVisionBody.
  ///
  /// In en, this message translates to:
  /// **'To become the leading digital platform that empowers students to make confident and personalized academic and career decisions through intelligent guidance and data-driven insights.'**
  String get homeVisionBody;

  /// No description provided for @homeMissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get homeMissionTitle;

  /// No description provided for @homeMissionBody.
  ///
  /// In en, this message translates to:
  /// **'Pathify aims to support high school students in choosing the university that suits them the most and by combining AI-powered recommendations, expert guidance, and comprehensive educational data. The platform seeks to reduce confusion, enhance decision-making, and help students align their interests, abilities, and career goals with the right educational opportunities.'**
  String get homeMissionBody;

  /// No description provided for @homeFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Interesting Features'**
  String get homeFeaturesTitle;

  /// No description provided for @homeFeaturesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Your Future - with the university that fits you.'**
  String get homeFeaturesSubtitle;

  /// No description provided for @homeFeatureSurvey.
  ///
  /// In en, this message translates to:
  /// **'Take survey'**
  String get homeFeatureSurvey;

  /// No description provided for @homeFeatureExploreUniversities.
  ///
  /// In en, this message translates to:
  /// **'Explore Universities'**
  String get homeFeatureExploreUniversities;

  /// No description provided for @homeFeatureCareerInsights.
  ///
  /// In en, this message translates to:
  /// **'Career Insights'**
  String get homeFeatureCareerInsights;

  /// No description provided for @homeFeatureCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare Universities'**
  String get homeFeatureCompare;

  /// No description provided for @homeTestimonialsTitle.
  ///
  /// In en, this message translates to:
  /// **'People says\nabout Courses'**
  String get homeTestimonialsTitle;

  /// No description provided for @homeShareFeedback.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback'**
  String get homeShareFeedback;

  /// No description provided for @homeReviewsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load reviews. Showing offline samples.'**
  String get homeReviewsLoadError;

  /// No description provided for @homeReviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews in Firebase yet. Add documents to the `feedbacks` collection or run:\nflutter run -t lib/dev_seed_feedbacks.dart -d windows'**
  String get homeReviewsEmpty;

  /// No description provided for @homeSubscribeTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscribe for a personalized recommendation'**
  String get homeSubscribeTitle;

  /// No description provided for @homeSubscribeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter faculty desired'**
  String get homeSubscribeHint;

  /// No description provided for @homeGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Browsing as guest'**
  String get homeGuestTitle;

  /// No description provided for @homeGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up to unlock everything'**
  String get homeGuestSubtitle;

  /// No description provided for @authRequiredSurvey.
  ///
  /// In en, this message translates to:
  /// **'Take survey'**
  String get authRequiredSurvey;

  /// No description provided for @authRequiredCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare Universities'**
  String get authRequiredCompare;

  /// No description provided for @authRequiredFeedback.
  ///
  /// In en, this message translates to:
  /// **'Share feedback'**
  String get authRequiredFeedback;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// No description provided for @profileEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditProfile;

  /// No description provided for @profileDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get profileDisplayName;

  /// No description provided for @profilePhotoUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Photo URL (optional)'**
  String get profilePhotoUrlOptional;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileSignOut;

  /// No description provided for @profileFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get profileFavorites;

  /// No description provided for @profileSavedStories.
  ///
  /// In en, this message translates to:
  /// **'Saved Stories'**
  String get profileSavedStories;

  /// No description provided for @profileSurveyComplete.
  ///
  /// In en, this message translates to:
  /// **'Survey Complete ✓'**
  String get profileSurveyComplete;

  /// No description provided for @profileSurveyPending.
  ///
  /// In en, this message translates to:
  /// **'Survey Pending'**
  String get profileSurveyPending;

  /// No description provided for @profileAssistant.
  ///
  /// In en, this message translates to:
  /// **'Pathify Assistant'**
  String get profileAssistant;

  /// No description provided for @profileAssistantSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask about colleges & careers'**
  String get profileAssistantSubtitle;

  /// No description provided for @profileSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileSectionAccount;

  /// No description provided for @profileSectionMyPathify.
  ///
  /// In en, this message translates to:
  /// **'My Pathify'**
  String get profileSectionMyPathify;

  /// No description provided for @profileSectionSupport.
  ///
  /// In en, this message translates to:
  /// **'Support & settings'**
  String get profileSectionSupport;

  /// No description provided for @profileMyRecommendations.
  ///
  /// In en, this message translates to:
  /// **'My Recommendations'**
  String get profileMyRecommendations;

  /// No description provided for @profilePlacementSurvey.
  ///
  /// In en, this message translates to:
  /// **'Placement Survey'**
  String get profilePlacementSurvey;

  /// No description provided for @profileCompareColleges.
  ///
  /// In en, this message translates to:
  /// **'Compare Colleges'**
  String get profileCompareColleges;

  /// No description provided for @profileExploreUniversities.
  ///
  /// In en, this message translates to:
  /// **'Explore Universities'**
  String get profileExploreUniversities;

  /// No description provided for @profileSearchColleges.
  ///
  /// In en, this message translates to:
  /// **'Search Colleges'**
  String get profileSearchColleges;

  /// No description provided for @profileSendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get profileSendFeedback;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get profileChangePassword;

  /// No description provided for @profilePasswordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent. Check your inbox.'**
  String get profilePasswordResetSent;

  /// No description provided for @profileSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get profileSchool;

  /// No description provided for @profileCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get profileCity;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profileMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get profileMemberSince;

  /// No description provided for @profileNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileNotSet;

  /// No description provided for @profileFavoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Explore universities and tap the bookmark icon to save them here.'**
  String get profileFavoritesEmpty;

  /// No description provided for @profileSavedStoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved stories yet. Bookmark stories in Community to see them here.'**
  String get profileSavedStoriesEmpty;

  /// No description provided for @profileBrowseStories.
  ///
  /// In en, this message translates to:
  /// **'Browse stories'**
  String get profileBrowseStories;

  /// No description provided for @profileFavoriteUniversity.
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get profileFavoriteUniversity;

  /// No description provided for @profileViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get profileViewAll;

  /// No description provided for @profileRetakeSurvey.
  ///
  /// In en, this message translates to:
  /// **'Retake survey'**
  String get profileRetakeSurvey;

  /// No description provided for @profileViewRecommendations.
  ///
  /// In en, this message translates to:
  /// **'View recommendations'**
  String get profileViewRecommendations;

  /// No description provided for @profileStartSurvey.
  ///
  /// In en, this message translates to:
  /// **'Start survey'**
  String get profileStartSurvey;

  /// No description provided for @collegeTitle.
  ///
  /// In en, this message translates to:
  /// **'College'**
  String get collegeTitle;

  /// No description provided for @collegeNotFound.
  ///
  /// In en, this message translates to:
  /// **'College not found.'**
  String get collegeNotFound;

  /// No description provided for @aboutProgram.
  ///
  /// In en, this message translates to:
  /// **'About Program'**
  String get aboutProgram;

  /// No description provided for @programs.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get programs;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @accreditations.
  ///
  /// In en, this message translates to:
  /// **'Accreditations'**
  String get accreditations;

  /// No description provided for @campuses.
  ///
  /// In en, this message translates to:
  /// **'Campuses'**
  String get campuses;

  /// No description provided for @futureJobs.
  ///
  /// In en, this message translates to:
  /// **'Future Jobs'**
  String get futureJobs;

  /// No description provided for @studentsSuffix.
  ///
  /// In en, this message translates to:
  /// **'+Students'**
  String get studentsSuffix;

  /// No description provided for @statPrograms.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get statPrograms;

  /// No description provided for @statStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get statStudents;

  /// No description provided for @statEmployment.
  ///
  /// In en, this message translates to:
  /// **'Employment'**
  String get statEmployment;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply Now'**
  String get applyNow;

  /// No description provided for @allProgramsTitle.
  ///
  /// In en, this message translates to:
  /// **'All Programs — {name}'**
  String allProgramsTitle(Object name);

  /// No description provided for @futureJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Future Jobs — {name}'**
  String futureJobsTitle(Object name);

  /// No description provided for @programLevelMaster.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get programLevelMaster;

  /// No description provided for @programLevelPhd.
  ///
  /// In en, this message translates to:
  /// **'PhD'**
  String get programLevelPhd;

  /// No description provided for @programLevelProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get programLevelProfessional;

  /// No description provided for @programLevelBachelor.
  ///
  /// In en, this message translates to:
  /// **'Bachelor'**
  String get programLevelBachelor;

  /// No description provided for @yearsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} years'**
  String yearsCount(Object count);

  /// No description provided for @growthLabel.
  ///
  /// In en, this message translates to:
  /// **'+{value} growth'**
  String growthLabel(Object value);

  /// No description provided for @universityTitle.
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get universityTitle;

  /// No description provided for @universityNotFound.
  ///
  /// In en, this message translates to:
  /// **'University not found.'**
  String get universityNotFound;

  /// No description provided for @institutionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Institution not found.'**
  String get institutionNotFound;

  /// No description provided for @signInToFavoriteUniversity.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save this university to favorites.'**
  String get signInToFavoriteUniversity;

  /// No description provided for @favoriteUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Could not update favorite.'**
  String get favoriteUpdateError;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @facultiesColleges.
  ///
  /// In en, this message translates to:
  /// **'Faculties & Colleges'**
  String get facultiesColleges;

  /// No description provided for @internationalRanking.
  ///
  /// In en, this message translates to:
  /// **'International Ranking'**
  String get internationalRanking;

  /// No description provided for @visitOfficialWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit Official Website'**
  String get visitOfficialWebsite;

  /// No description provided for @factLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get factLocation;

  /// No description provided for @factFounded.
  ///
  /// In en, this message translates to:
  /// **'Founded'**
  String get factFounded;

  /// No description provided for @factType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get factType;

  /// No description provided for @factCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get factCountry;

  /// No description provided for @internshipTitle.
  ///
  /// In en, this message translates to:
  /// **'Internship'**
  String get internshipTitle;

  /// No description provided for @listingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Listing not found.'**
  String get listingNotFound;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @communityStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Stories'**
  String get communityStoriesTitle;

  /// No description provided for @communityStoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Inspiring stories from our community members'**
  String get communityStoriesSubtitle;

  /// No description provided for @offlineContent.
  ///
  /// In en, this message translates to:
  /// **'Showing offline content.'**
  String get offlineContent;

  /// No description provided for @storySavedError.
  ///
  /// In en, this message translates to:
  /// **'Could not update saved.'**
  String get storySavedError;

  /// No description provided for @storyShareSuffix.
  ///
  /// In en, this message translates to:
  /// **'Read more on Pathify!'**
  String get storyShareSuffix;

  /// No description provided for @careerInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Career Insights'**
  String get careerInsightsTitle;

  /// No description provided for @careerInsightsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn from industry experts and leaders'**
  String get careerInsightsSubtitle;

  /// No description provided for @insightNotFound.
  ///
  /// In en, this message translates to:
  /// **'Insight not found.'**
  String get insightNotFound;

  /// No description provided for @searchScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchScreenTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search colleges, institutions...'**
  String get searchHint;

  /// No description provided for @popularSearches.
  ///
  /// In en, this message translates to:
  /// **'Popular Searches'**
  String get popularSearches;

  /// No description provided for @searchTermEngineering.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get searchTermEngineering;

  /// No description provided for @searchTermMaritime.
  ///
  /// In en, this message translates to:
  /// **'Maritime'**
  String get searchTermMaritime;

  /// No description provided for @searchTermAI.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get searchTermAI;

  /// No description provided for @searchTermMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get searchTermMedicine;

  /// No description provided for @searchTermBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get searchTermBusiness;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or browse universities from home.'**
  String get noResultsBody;

  /// No description provided for @resultAaastmtCollege.
  ///
  /// In en, this message translates to:
  /// **'AASTMT College'**
  String get resultAaastmtCollege;

  /// No description provided for @resultArabInstitution.
  ///
  /// In en, this message translates to:
  /// **'Arab Region Institution'**
  String get resultArabInstitution;

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare Colleges'**
  String get compareTitle;

  /// No description provided for @compareClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get compareClearAll;

  /// No description provided for @compareAddCollege.
  ///
  /// In en, this message translates to:
  /// **'Add College'**
  String get compareAddCollege;

  /// No description provided for @compareMaxThree.
  ///
  /// In en, this message translates to:
  /// **'Maximum 3 colleges'**
  String get compareMaxThree;

  /// No description provided for @compareEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare up to 3 colleges\nside by side'**
  String get compareEmptyTitle;

  /// No description provided for @compareEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap \"+ Add College\" to start\ncomparing programs, tuition, and more.'**
  String get compareEmptySubtitle;

  /// No description provided for @comparePickCollege.
  ///
  /// In en, this message translates to:
  /// **'Pick a college'**
  String get comparePickCollege;

  /// No description provided for @compareFinancialEstimate.
  ///
  /// In en, this message translates to:
  /// **'Tuition (EGP/yr est.)'**
  String get compareFinancialEstimate;

  /// No description provided for @surveyIntro.
  ///
  /// In en, this message translates to:
  /// **'Please complete this survey so we can learn more about you and help match you with the faculty that suits you best.'**
  String get surveyIntro;

  /// No description provided for @surveyAnswerRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an answer to continue.'**
  String get surveyAnswerRequired;

  /// No description provided for @surveyMaxChars.
  ///
  /// In en, this message translates to:
  /// **'Answer must be {max} characters or fewer.'**
  String surveyMaxChars(Object max);

  /// No description provided for @surveyNumbersOnly.
  ///
  /// In en, this message translates to:
  /// **'Please use numbers only.'**
  String get surveyNumbersOnly;

  /// No description provided for @surveyAgeRealistic.
  ///
  /// In en, this message translates to:
  /// **'Please enter a realistic age (10–120).'**
  String get surveyAgeRealistic;

  /// No description provided for @surveyBudgetPositive.
  ///
  /// In en, this message translates to:
  /// **'Please enter a positive budget amount (numbers only).'**
  String get surveyBudgetPositive;

  /// No description provided for @surveyValidDecimal.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number (e.g. 3.6 or 85).'**
  String get surveyValidDecimal;

  /// No description provided for @surveyGradeRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a GPA or grade between 0 and 100.'**
  String get surveyGradeRange;

  /// No description provided for @surveySelectOption.
  ///
  /// In en, this message translates to:
  /// **'Please select an option.'**
  String get surveySelectOption;

  /// No description provided for @surveySelectListedSingle.
  ///
  /// In en, this message translates to:
  /// **'Please select one of the listed options.'**
  String get surveySelectListedSingle;

  /// No description provided for @surveySelectMulti.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one option.'**
  String get surveySelectMulti;

  /// No description provided for @surveyOnlyListedMulti.
  ///
  /// In en, this message translates to:
  /// **'Please only choose from the listed options.'**
  String get surveyOnlyListedMulti;

  /// No description provided for @surveySaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check your connection and try again.'**
  String get surveySaveError;

  /// No description provided for @surveyQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String surveyQuestionProgress(int current, int total);

  /// No description provided for @surveyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get surveyPrevious;

  /// No description provided for @surveySubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit survey'**
  String get surveySubmit;

  /// No description provided for @surveyAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Start typing your answer here…'**
  String get surveyAnswerHint;

  /// No description provided for @surveyCharCount.
  ///
  /// In en, this message translates to:
  /// **'{used} / {max} characters'**
  String surveyCharCount(Object used, Object max);

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Please log in to send feedback.'**
  String get feedbackLoginRequired;

  /// No description provided for @feedbackThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you — your feedback was sent.'**
  String get feedbackThankYou;

  /// No description provided for @feedbackSendError.
  ///
  /// In en, this message translates to:
  /// **'Could not send feedback. Try again.'**
  String get feedbackSendError;

  /// No description provided for @exploreUniversitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore Universities'**
  String get exploreUniversitiesTitle;

  /// No description provided for @exploreInternshipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Internships'**
  String get exploreInternshipsTitle;

  /// No description provided for @recommendationsMissingDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Survey required'**
  String get recommendationsMissingDataTitle;

  /// No description provided for @recommendationsMissingDataBody.
  ///
  /// In en, this message translates to:
  /// **'Complete the placement survey first to see personalized recommendations.'**
  String get recommendationsMissingDataBody;

  /// No description provided for @recommendationsGoSurvey.
  ///
  /// In en, this message translates to:
  /// **'Take survey'**
  String get recommendationsGoSurvey;

  /// No description provided for @recommendationsTitle.
  ///
  /// In en, this message translates to:
  /// **'🏆 Your Recommendations'**
  String get recommendationsTitle;

  /// No description provided for @recommendationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Based on your survey'**
  String get recommendationsSubtitle;

  /// No description provided for @recommendationsOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Sample recommendations — complete the survey for personalised matches'**
  String get recommendationsOfflineBanner;

  /// No description provided for @recommendationsShareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share Results'**
  String get recommendationsShareTooltip;

  /// No description provided for @recommendationsLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysing your profile...'**
  String get recommendationsLoadingTitle;

  /// No description provided for @recommendationsLoadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This may take a few seconds'**
  String get recommendationsLoadingSubtitle;

  /// No description provided for @recommendationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load recommendations'**
  String get recommendationsLoadError;

  /// No description provided for @recommendationsConfidence.
  ///
  /// In en, this message translates to:
  /// **'{pct}% match'**
  String recommendationsConfidence(Object pct);

  /// No description provided for @recommendationsExploreCollege.
  ///
  /// In en, this message translates to:
  /// **'Explore College'**
  String get recommendationsExploreCollege;

  /// No description provided for @recommendationsRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake Survey'**
  String get recommendationsRetake;

  /// No description provided for @recommendationsShare.
  ///
  /// In en, this message translates to:
  /// **'Share Results'**
  String get recommendationsShare;

  /// No description provided for @chatbotTitle.
  ///
  /// In en, this message translates to:
  /// **'Pathify Assistant'**
  String get chatbotTitle;

  /// No description provided for @chatbotClearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get chatbotClearTooltip;

  /// No description provided for @chatbotOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use live AI, or ask anything — offline college data still works.'**
  String get chatbotOfflineBanner;

  /// No description provided for @chatbotGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi! I\'m Pathify Assistant 🎓 I can help you explore AASTMT colleges, understand admission requirements, discover career paths, and find the right program for you. What would you like to know?'**
  String get chatbotGreeting;

  /// No description provided for @chatbotInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about colleges or careers…'**
  String get chatbotInputHint;

  /// No description provided for @chatbotSignInBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your chat history across sessions.'**
  String get chatbotSignInBanner;

  /// No description provided for @chatbotLoadingHistory.
  ///
  /// In en, this message translates to:
  /// **'Loading your conversation…'**
  String get chatbotLoadingHistory;

  /// No description provided for @chatbotToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatbotToday;

  /// No description provided for @chatbotYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatbotYesterday;

  /// No description provided for @chatbotStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'AI ready'**
  String get chatbotStatusOnline;

  /// No description provided for @chatbotStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline knowledge base'**
  String get chatbotStatusOffline;

  /// No description provided for @chatbotStatusThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get chatbotStatusThinking;

  /// No description provided for @chatbotReferenceButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reference Pathify data'**
  String get chatbotReferenceButtonTooltip;

  /// No description provided for @chatbotReferencePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Reference from Pathify'**
  String get chatbotReferencePickerTitle;

  /// No description provided for @chatbotReferenceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search colleges, universities, internships…'**
  String get chatbotReferenceSearchHint;

  /// No description provided for @chatbotReferenceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matches — try another name'**
  String get chatbotReferenceEmpty;

  /// No description provided for @chatbotSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources in Pathify'**
  String get chatbotSourcesLabel;

  /// No description provided for @chatbotAttachedLabel.
  ///
  /// In en, this message translates to:
  /// **'Asking about'**
  String get chatbotAttachedLabel;

  /// No description provided for @chatbotClearAttachment.
  ///
  /// In en, this message translates to:
  /// **'Clear topic'**
  String get chatbotClearAttachment;

  /// No description provided for @exploreTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse featured colleges'**
  String get exploreTileSubtitle;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your university journey with confidence.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeHaveAccountPrefix.
  ///
  /// In en, this message translates to:
  /// **'If you already have an account, '**
  String get welcomeHaveAccountPrefix;

  /// No description provided for @welcomeLogInLink.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get welcomeLogInLink;

  /// No description provided for @readArticle.
  ///
  /// In en, this message translates to:
  /// **'Read article'**
  String get readArticle;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link.'**
  String get couldNotOpenLink;

  /// No description provided for @surveyTitle.
  ///
  /// In en, this message translates to:
  /// **'survey'**
  String get surveyTitle;

  /// No description provided for @compareCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get compareCategory;

  /// No description provided for @compareCollegeName.
  ///
  /// In en, this message translates to:
  /// **'College Name'**
  String get compareCollegeName;

  /// No description provided for @compareFounded.
  ///
  /// In en, this message translates to:
  /// **'Founded'**
  String get compareFounded;

  /// No description provided for @compareCampuses.
  ///
  /// In en, this message translates to:
  /// **'Campuses'**
  String get compareCampuses;

  /// No description provided for @compareStudentsEst.
  ///
  /// In en, this message translates to:
  /// **'Students Est.'**
  String get compareStudentsEst;

  /// No description provided for @compareEmploymentPct.
  ///
  /// In en, this message translates to:
  /// **'Employment %'**
  String get compareEmploymentPct;

  /// No description provided for @compareTuitionEgp.
  ///
  /// In en, this message translates to:
  /// **'Tuition (EGP/yr)'**
  String get compareTuitionEgp;

  /// No description provided for @compareAdmissionMin.
  ///
  /// In en, this message translates to:
  /// **'Admission Min%'**
  String get compareAdmissionMin;

  /// No description provided for @compareAccreditations.
  ///
  /// In en, this message translates to:
  /// **'Accreditations'**
  String get compareAccreditations;

  /// No description provided for @compareContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get compareContact;

  /// No description provided for @compareSelectCollege.
  ///
  /// In en, this message translates to:
  /// **'Select a College'**
  String get compareSelectCollege;

  /// No description provided for @compareSearchColleges.
  ///
  /// In en, this message translates to:
  /// **'Search colleges...'**
  String get compareSearchColleges;

  /// No description provided for @searchFindCollegesTitle.
  ///
  /// In en, this message translates to:
  /// **'Find Colleges & Institutions'**
  String get searchFindCollegesTitle;

  /// No description provided for @searchFindCollegesBody.
  ///
  /// In en, this message translates to:
  /// **'Search across AASTMT colleges and\nArab institutions by name or country.'**
  String get searchFindCollegesBody;

  /// No description provided for @searchNoResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String searchNoResultsFor(Object query);

  /// No description provided for @searchTryDifferentKeywords.
  ///
  /// In en, this message translates to:
  /// **'Try different keywords or browse\nusing the tabs above.'**
  String get searchTryDifferentKeywords;

  /// No description provided for @searchAaastmtColleges.
  ///
  /// In en, this message translates to:
  /// **'AASTMT Colleges'**
  String get searchAaastmtColleges;

  /// No description provided for @searchArabInstitutions.
  ///
  /// In en, this message translates to:
  /// **'Arab Institutions'**
  String get searchArabInstitutions;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingPage1Tag.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get onboardingPage1Tag;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Find the\nright university'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Body.
  ///
  /// In en, this message translates to:
  /// **'Browse curated programs across top universities and filter by what actually matters to you — faculty, location, language and more.'**
  String get onboardingPage1Body;

  /// No description provided for @onboardingPage2Tag.
  ///
  /// In en, this message translates to:
  /// **'Decide'**
  String get onboardingPage2Tag;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Compare faculties\nside-by-side'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Body.
  ///
  /// In en, this message translates to:
  /// **'See programs next to each other in seconds. Tuition, fields of study and outcomes — no more juggling 12 browser tabs.'**
  String get onboardingPage2Body;

  /// No description provided for @onboardingPage3Tag.
  ///
  /// In en, this message translates to:
  /// **'Grow'**
  String get onboardingPage3Tag;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In en, this message translates to:
  /// **'Insights from\nreal students'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Body.
  ///
  /// In en, this message translates to:
  /// **'Learn from career stories, expert tips and community reviews so your next decision is data-backed and human-real.'**
  String get onboardingPage3Body;

  /// No description provided for @feedbackYourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get feedbackYourFeedback;

  /// No description provided for @feedbackTellUs.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you think'**
  String get feedbackTellUs;

  /// No description provided for @feedbackSharingAs.
  ///
  /// In en, this message translates to:
  /// **'Sharing as {name}'**
  String feedbackSharingAs(Object name);

  /// No description provided for @feedbackRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get feedbackRating;

  /// No description provided for @feedbackReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Your review*'**
  String get feedbackReviewHint;

  /// No description provided for @feedbackReviewMinLength.
  ///
  /// In en, this message translates to:
  /// **'Please write at least 10 characters'**
  String get feedbackReviewMinLength;

  /// No description provided for @feedbackSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get feedbackSending;

  /// No description provided for @feedbackSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit feedback'**
  String get feedbackSubmit;

  /// No description provided for @exploreUniversitiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover colleges and compare options'**
  String get exploreUniversitiesSubtitle;

  /// No description provided for @exploreNoColleges.
  ///
  /// In en, this message translates to:
  /// **'No colleges available.'**
  String get exploreNoColleges;

  /// No description provided for @exploreTabAastmt.
  ///
  /// In en, this message translates to:
  /// **'🏛️  Arab Academy'**
  String get exploreTabAastmt;

  /// No description provided for @exploreTabArabUniversities.
  ///
  /// In en, this message translates to:
  /// **'🌍  Arab Universities'**
  String get exploreTabArabUniversities;

  /// No description provided for @exploreNoInstitutionsForCountry.
  ///
  /// In en, this message translates to:
  /// **'No institutions found for this country.'**
  String get exploreNoInstitutionsForCountry;

  /// No description provided for @exploreFoundedEst.
  ///
  /// In en, this message translates to:
  /// **'Est. {year}'**
  String exploreFoundedEst(Object year);

  /// No description provided for @exploreInternshipsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore opportunities from top companies'**
  String get exploreInternshipsSubtitle;

  /// No description provided for @exploreInternshipsOffline.
  ///
  /// In en, this message translates to:
  /// **'Showing offline listings.'**
  String get exploreInternshipsOffline;

  /// No description provided for @exploreInternshipsHero.
  ///
  /// In en, this message translates to:
  /// **'Find Your Perfect Internship'**
  String get exploreInternshipsHero;

  /// No description provided for @insightNoContent.
  ///
  /// In en, this message translates to:
  /// **'No detailed content available for this insight yet.'**
  String get insightNoContent;

  /// No description provided for @insightShareThis.
  ///
  /// In en, this message translates to:
  /// **'Share this Insight'**
  String get insightShareThis;

  /// No description provided for @insightShareVia.
  ///
  /// In en, this message translates to:
  /// **'Shared via Pathify'**
  String get insightShareVia;

  /// No description provided for @recommendationsShareIntro.
  ///
  /// In en, this message translates to:
  /// **'My Pathify College Recommendations:'**
  String get recommendationsShareIntro;

  /// No description provided for @recommendationsShareLine.
  ///
  /// In en, this message translates to:
  /// **'{rank}. {college} — {pct}% match'**
  String recommendationsShareLine(int rank, Object college, Object pct);

  /// No description provided for @recommendationsShareFooter.
  ///
  /// In en, this message translates to:
  /// **'Discover yours at pathify.app'**
  String get recommendationsShareFooter;

  /// No description provided for @emDash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get emDash;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Be the first to share your experience!'**
  String get reviewsEmpty;

  /// No description provided for @reviewsSignInToReview.
  ///
  /// In en, this message translates to:
  /// **'Sign in to write a review'**
  String get reviewsSignInToReview;

  /// No description provided for @reviewsWriteReview.
  ///
  /// In en, this message translates to:
  /// **'Write a Review'**
  String get reviewsWriteReview;

  /// No description provided for @reviewsRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get reviewsRating;

  /// No description provided for @reviewsYourReview.
  ///
  /// In en, this message translates to:
  /// **'Your review*'**
  String get reviewsYourReview;

  /// No description provided for @reviewsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get reviewsSubmit;

  /// No description provided for @reviewsMinLength.
  ///
  /// In en, this message translates to:
  /// **'Please write at least 10 characters'**
  String get reviewsMinLength;

  /// No description provided for @reviewsProfanity.
  ///
  /// In en, this message translates to:
  /// **'Your review contains inappropriate language. Please revise it.'**
  String get reviewsProfanity;

  /// No description provided for @reviewsSubmittedPending.
  ///
  /// In en, this message translates to:
  /// **'Review submitted! It will appear after admin approval.'**
  String get reviewsSubmittedPending;

  /// No description provided for @reviewsSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Could not submit review. Try again.'**
  String get reviewsSubmitError;

  /// No description provided for @reviewsAlreadyReviewed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already reviewed this.'**
  String get reviewsAlreadyReviewed;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboardTitle;

  /// No description provided for @adminPendingReviews.
  ///
  /// In en, this message translates to:
  /// **'Pending Reviews'**
  String get adminPendingReviews;

  /// No description provided for @adminNoPendingReviews.
  ///
  /// In en, this message translates to:
  /// **'No pending reviews — all caught up!'**
  String get adminNoPendingReviews;

  /// No description provided for @adminApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminApprove;

  /// No description provided for @adminReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get adminReject;

  /// No description provided for @adminRejectReview.
  ///
  /// In en, this message translates to:
  /// **'Reject Review'**
  String get adminRejectReview;

  /// No description provided for @adminRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get adminRejectReason;

  /// No description provided for @adminAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied. Admins only.'**
  String get adminAccessDenied;

  /// No description provided for @profileRoleStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get profileRoleStudent;

  /// No description provided for @profileRoleReviewer.
  ///
  /// In en, this message translates to:
  /// **'Reviewer'**
  String get profileRoleReviewer;

  /// No description provided for @profileRoleUniAdmin.
  ///
  /// In en, this message translates to:
  /// **'Uni Admin'**
  String get profileRoleUniAdmin;

  /// No description provided for @profileRoleSystemAdmin.
  ///
  /// In en, this message translates to:
  /// **'System Admin'**
  String get profileRoleSystemAdmin;

  /// No description provided for @profileAdminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get profileAdminDashboard;

  /// No description provided for @qaTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions & Answers'**
  String get qaTitle;

  /// No description provided for @qaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No answered questions yet. Ask the first one!'**
  String get qaEmpty;

  /// No description provided for @qaSignInToAsk.
  ///
  /// In en, this message translates to:
  /// **'Sign in to ask a question'**
  String get qaSignInToAsk;

  /// No description provided for @qaAskQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask a Question'**
  String get qaAskQuestion;

  /// No description provided for @qaYourQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your question*'**
  String get qaYourQuestion;

  /// No description provided for @qaSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit Question'**
  String get qaSubmit;

  /// No description provided for @qaMinLength.
  ///
  /// In en, this message translates to:
  /// **'Please write at least 10 characters'**
  String get qaMinLength;

  /// No description provided for @qaSubmittedPending.
  ///
  /// In en, this message translates to:
  /// **'Question submitted! An admin will answer soon.'**
  String get qaSubmittedPending;

  /// No description provided for @qaSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Could not submit question. Try again.'**
  String get qaSubmitError;

  /// No description provided for @adminPendingQuestions.
  ///
  /// In en, this message translates to:
  /// **'Pending Questions'**
  String get adminPendingQuestions;

  /// No description provided for @adminNoPendingQuestions.
  ///
  /// In en, this message translates to:
  /// **'No pending questions.'**
  String get adminNoPendingQuestions;

  /// No description provided for @adminAnswerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Answer Question'**
  String get adminAnswerQuestion;

  /// No description provided for @adminYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get adminYourAnswer;

  /// No description provided for @adminSubmitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Submit Answer'**
  String get adminSubmitAnswer;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileNotificationPrefs.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences'**
  String get profileNotificationPrefs;

  /// No description provided for @profileEssentialAlerts.
  ///
  /// In en, this message translates to:
  /// **'Essential alerts (deadlines)'**
  String get profileEssentialAlerts;

  /// No description provided for @profileMarketingAlerts.
  ///
  /// In en, this message translates to:
  /// **'Tips & updates'**
  String get profileMarketingAlerts;

  /// No description provided for @profileExportData.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get profileExportData;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get profileDeleteConfirmTitle;

  /// No description provided for @profileDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your profile, favorites, and chat history. This cannot be undone.'**
  String get profileDeleteConfirmBody;

  /// No description provided for @profileDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account deleted.'**
  String get profileDeleteSuccess;

  /// No description provided for @profileDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account. Try signing in again.'**
  String get profileDeleteError;

  /// No description provided for @profileVerifyEmailBanner.
  ///
  /// In en, this message translates to:
  /// **'Verify your email to unlock all features.'**
  String get profileVerifyEmailBanner;

  /// No description provided for @profileResendVerification.
  ///
  /// In en, this message translates to:
  /// **'Resend verification'**
  String get profileResendVerification;

  /// No description provided for @profileVerificationSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent.'**
  String get profileVerificationSent;

  /// No description provided for @profileExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data exported — choose where to save.'**
  String get profileExportSuccess;

  /// No description provided for @profileSectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get profileSectionPrivacy;

  /// No description provided for @homeSubscribeSaved.
  ///
  /// In en, this message translates to:
  /// **'Interest saved! We\'ll notify you about matching programs.'**
  String get homeSubscribeSaved;

  /// No description provided for @homeSubscribeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your faculty interest.'**
  String get homeSubscribeSignIn;

  /// No description provided for @financialEstimateTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated Yearly Cost'**
  String get financialEstimateTitle;

  /// No description provided for @financialEstimateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Data Currently Unavailable'**
  String get financialEstimateUnavailable;

  /// No description provided for @financialEstimateCity.
  ///
  /// In en, this message translates to:
  /// **'Based on {city} living costs'**
  String financialEstimateCity(Object city);

  /// No description provided for @financialTuition.
  ///
  /// In en, this message translates to:
  /// **'Tuition'**
  String get financialTuition;

  /// No description provided for @financialLiving.
  ///
  /// In en, this message translates to:
  /// **'Living expenses'**
  String get financialLiving;

  /// No description provided for @financialTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get financialTransport;

  /// No description provided for @financialTotalYearly.
  ///
  /// In en, this message translates to:
  /// **'Total (est.)'**
  String get financialTotalYearly;

  /// No description provided for @searchFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilters;

  /// No description provided for @searchFilterCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get searchFilterCity;

  /// No description provided for @searchFilterCityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alexandria'**
  String get searchFilterCityHint;

  /// No description provided for @searchFilterTuitionMin.
  ///
  /// In en, this message translates to:
  /// **'Min tuition (EGP)'**
  String get searchFilterTuitionMin;

  /// No description provided for @searchFilterTuitionMax.
  ///
  /// In en, this message translates to:
  /// **'Max tuition (EGP)'**
  String get searchFilterTuitionMax;

  /// No description provided for @searchFilterLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get searchFilterLanguage;

  /// No description provided for @searchFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get searchFilterApply;

  /// No description provided for @searchFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchFilterClear;

  /// No description provided for @searchFilterLanguageAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get searchFilterLanguageAny;

  /// No description provided for @searchFilterLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get searchFilterLanguageEn;

  /// No description provided for @searchFilterLanguageAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get searchFilterLanguageAr;

  /// No description provided for @careerDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Data Currently Unavailable — labor market data for this program has not yet been published. Check back after the next data refresh.'**
  String get careerDataUnavailable;

  /// No description provided for @careerJobTitles.
  ///
  /// In en, this message translates to:
  /// **'Job Titles'**
  String get careerJobTitles;

  /// No description provided for @careerSalaryBand.
  ///
  /// In en, this message translates to:
  /// **'Salary Range (EGP / month)'**
  String get careerSalaryBand;

  /// No description provided for @careerEntryLevel.
  ///
  /// In en, this message translates to:
  /// **'Entry level (0–2 yrs)'**
  String get careerEntryLevel;

  /// No description provided for @careerMidCareer.
  ///
  /// In en, this message translates to:
  /// **'Mid-career (3–7 yrs)'**
  String get careerMidCareer;

  /// No description provided for @careerEmploymentRate.
  ///
  /// In en, this message translates to:
  /// **'Graduate employment rate'**
  String get careerEmploymentRate;

  /// No description provided for @careerFutureTrends.
  ///
  /// In en, this message translates to:
  /// **'Future Trends'**
  String get careerFutureTrends;

  /// No description provided for @careerDataSources.
  ///
  /// In en, this message translates to:
  /// **'Data sources'**
  String get careerDataSources;

  /// No description provided for @demandHigh.
  ///
  /// In en, this message translates to:
  /// **'High Demand'**
  String get demandHigh;

  /// No description provided for @demandMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium Demand'**
  String get demandMedium;

  /// No description provided for @demandLow.
  ///
  /// In en, this message translates to:
  /// **'Low Demand'**
  String get demandLow;

  /// No description provided for @financialCityLabel.
  ///
  /// In en, this message translates to:
  /// **'Campus city'**
  String get financialCityLabel;

  /// No description provided for @financialTotalProgram.
  ///
  /// In en, this message translates to:
  /// **'Total ({years}-yr program)'**
  String financialTotalProgram(int years);

  /// No description provided for @careerLaborMarketTab.
  ///
  /// In en, this message translates to:
  /// **'Labor Market'**
  String get careerLaborMarketTab;

  /// No description provided for @careerGuidesTab.
  ///
  /// In en, this message translates to:
  /// **'Guides'**
  String get careerGuidesTab;

  /// No description provided for @careerBrowseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse AASTMT programs by demand and salary outlook'**
  String get careerBrowseSubtitle;

  /// No description provided for @careerFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All fields'**
  String get careerFilterAll;

  /// No description provided for @careerNoProgramsForFilter.
  ///
  /// In en, this message translates to:
  /// **'No programs match this demand level. Try another filter or view all fields.'**
  String get careerNoProgramsForFilter;

  /// No description provided for @adminCareerDataGaps.
  ///
  /// In en, this message translates to:
  /// **'Career Data Gaps'**
  String get adminCareerDataGaps;

  /// No description provided for @adminNoCareerDataGaps.
  ///
  /// In en, this message translates to:
  /// **'All seeded programs have career data or are correctly marked unavailable.'**
  String get adminNoCareerDataGaps;

  /// No description provided for @adminViewProgram.
  ///
  /// In en, this message translates to:
  /// **'View program'**
  String get adminViewProgram;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
