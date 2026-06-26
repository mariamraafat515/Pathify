// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pathify';

  @override
  String get navHome => 'HOME';

  @override
  String get navExplore => 'EXPLORE';

  @override
  String get navInsights => 'INSIGHTS';

  @override
  String get navStories => 'STORIES';

  @override
  String get next => 'Next';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get goBack => 'Go back';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get tryAgain => 'Try again';

  @override
  String get share => 'Share';

  @override
  String get open => 'Open';

  @override
  String get browse => 'browse';

  @override
  String get student => 'Student';

  @override
  String get loading => 'Loading…';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get letsGetStarted => 'Let\'s get started';

  @override
  String get logIn => 'Log In';

  @override
  String get signUp => 'Sign up';

  @override
  String get forgotPassword => 'forget password?';

  @override
  String get loggingIn => 'Logging in…';

  @override
  String get creatingAccount => 'Creating account…';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get createAccount => 'Create your account';

  @override
  String get homeSignedInTagline =>
      'Universities, careers, and insights — tailored to you.';

  @override
  String get emailLabel => 'Email*';

  @override
  String get passwordLabel => 'Password*';

  @override
  String get createPassword => 'Create password';

  @override
  String get passwordHintSignUp => 'Min 8 chars, 1 uppercase, 1 special';

  @override
  String get passwordRuleLength => 'At least 8 characters';

  @override
  String get passwordRuleUppercase => 'One uppercase letter';

  @override
  String get passwordRuleSpecial => 'One special character';

  @override
  String get confirmPassword => 'Confirm Password*';

  @override
  String get fullName => 'Full Name*';

  @override
  String get phoneNumber => 'Your number*';

  @override
  String get phoneNationalHint => 'National mobile number*';

  @override
  String get searchCountryOrCode => 'Search country or dial code';

  @override
  String get schoolName => 'High school name*';

  @override
  String get city => 'City / governorate*';

  @override
  String get dateOfBirth => 'Date of birth*';

  @override
  String get preferredLanguage => 'Preferred app language*';

  @override
  String get genderLabel => 'Gender*';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get profilePhotoLabel => 'Profile picture';

  @override
  String get profilePhotoHint => 'Tap to add from gallery or camera';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get passwordTooShortSignUp => 'Password must be at least 8 characters';

  @override
  String get passwordUppercase => 'Must contain an uppercase letter';

  @override
  String get passwordSpecial => 'Must contain a special character';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get nameRequired => 'Full name is required';

  @override
  String get nameTooShort => 'Name must be at least 3 characters';

  @override
  String get phoneRequired => 'Phone number is required';

  @override
  String get phoneInvalid => 'Enter a valid phone number';

  @override
  String get schoolRequired => 'School name is required';

  @override
  String get schoolTooShort => 'School name must be at least 2 characters';

  @override
  String get cityRequired => 'City is required';

  @override
  String get cityTooShort => 'City must be at least 2 characters';

  @override
  String get dobRequired => 'Please select your date of birth';

  @override
  String get dobTooYoung => 'You must be at least 14 years old';

  @override
  String get dobTooOld => 'Please enter a valid student age';

  @override
  String get languageRequired => 'Please choose a language';

  @override
  String get genderRequired => 'Please select your gender';

  @override
  String get photoPickError =>
      'We couldn\'t access the photo. Check permissions and try again.';

  @override
  String get fixValidationErrors => 'Please correct the highlighted fields.';

  @override
  String get loginGenericError => 'Something went wrong. Please try again.';

  @override
  String get resetEnterEmailFirst =>
      'Enter the email you use for this account first.';

  @override
  String get resetEmailSent => 'Password reset email sent.';

  @override
  String get accountCreated => 'Account created successfully.';

  @override
  String get signUpCreateFailed =>
      'Failed to create account. Please try again.';

  @override
  String get signupGenericError => 'Something went wrong. Please try again.';

  @override
  String get signupFailedGeneric => 'Failed to sign up. Please try again.';

  @override
  String get signupEmailInUse =>
      'This email is already in use. Please log in instead.';

  @override
  String get signupWeakPassword => 'Password is too weak.';

  @override
  String get accountCreatedPhotoUploadFailed =>
      'Account created, but the profile photo could not be uploaded.';

  @override
  String get authUnlockTitle => 'Unlock the full Pathify';

  @override
  String get authUnlockSubtitle =>
      'Sign in to save favorites, send feedback and access personalised features. You can keep browsing as a guest if you prefer.';

  @override
  String get authContinueGuest => 'Continue as guest';

  @override
  String get authRequiredTitle => 'Account required';

  @override
  String authRequiredSubtitle(Object feature) {
    return '“$feature” is available for signed-in students. Log in or create a free account to continue.';
  }

  @override
  String get authNotNow => 'Not now';

  @override
  String get loginFailedGeneric => 'Login failed. Please try again.';

  @override
  String get loginNoUserFound =>
      'No user found with this email. Please sign up first.';

  @override
  String get loginWrongCredentials => 'Incorrect email or password.';

  @override
  String get loginInvalidEmailCredential => 'Invalid email address.';

  @override
  String get resetCouldNotSend => 'Could not send reset email. Try again.';

  @override
  String get resetNoAccountForEmail => 'No account found for this email.';

  @override
  String get loginNoAccountPrompt => 'if you don\'t have an account ';

  @override
  String get loginSignUpLink => 'Sign Up';

  @override
  String get goodMorning => 'Good morning,';

  @override
  String get goodAfternoon => 'Good afternoon,';

  @override
  String get goodEvening => 'Good evening,';

  @override
  String get homeHeroTitle => 'Build Your\nPath';

  @override
  String get homeHeroSubtitle => '— Start Exploring ';

  @override
  String get homeHeroTagline =>
      'Take the first step in building the future\nthat fits you.';

  @override
  String get homePromoTitle => 'Biggest Online\nPlatform For\nUniversities';

  @override
  String get homeTrustedGuidance => 'Trusted Guidance';

  @override
  String get homeVisionTitle => 'Vision';

  @override
  String get homeVisionBody =>
      'To become the leading digital platform that empowers students to make confident and personalized academic and career decisions through intelligent guidance and data-driven insights.';

  @override
  String get homeMissionTitle => 'Mission';

  @override
  String get homeMissionBody =>
      'Pathify aims to support high school students in choosing the university that suits them the most and by combining AI-powered recommendations, expert guidance, and comprehensive educational data. The platform seeks to reduce confusion, enhance decision-making, and help students align their interests, abilities, and career goals with the right educational opportunities.';

  @override
  String get homeFeaturesTitle => 'Interesting Features';

  @override
  String get homeFeaturesSubtitle =>
      'Unlock Your Future - with the university that fits you.';

  @override
  String get homeFeatureSurvey => 'Take survey';

  @override
  String get homeFeatureExploreUniversities => 'Explore Universities';

  @override
  String get homeFeatureCareerInsights => 'Career Insights';

  @override
  String get homeFeatureCompare => 'Compare Universities';

  @override
  String get homeTestimonialsTitle => 'People says\nabout Courses';

  @override
  String get homeShareFeedback => 'Share your feedback';

  @override
  String get homeReviewsLoadError =>
      'Could not load reviews. Showing offline samples.';

  @override
  String get homeReviewsEmpty =>
      'No reviews in Firebase yet. Add documents to the `feedbacks` collection or run:\nflutter run -t lib/dev_seed_feedbacks.dart -d windows';

  @override
  String get homeSubscribeTitle =>
      'Subscribe for a personalized recommendation';

  @override
  String get homeSubscribeHint => 'Enter faculty desired';

  @override
  String get homeGuestTitle => 'Browsing as guest';

  @override
  String get homeGuestSubtitle => 'Log in or sign up to unlock everything';

  @override
  String get authRequiredSurvey => 'Take survey';

  @override
  String get authRequiredCompare => 'Compare Universities';

  @override
  String get authRequiredFeedback => 'Share feedback';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileEditProfile => 'Edit Profile';

  @override
  String get profileDisplayName => 'Display Name';

  @override
  String get profilePhotoUrlOptional => 'Photo URL (optional)';

  @override
  String get profileSignOut => 'Sign Out';

  @override
  String get profileFavorites => 'Favorites';

  @override
  String get profileSavedStories => 'Saved Stories';

  @override
  String get profileSurveyComplete => 'Survey Complete ✓';

  @override
  String get profileSurveyPending => 'Survey Pending';

  @override
  String get profileAssistant => 'Pathify Assistant';

  @override
  String get profileAssistantSubtitle => 'Ask about colleges & careers';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileSectionMyPathify => 'My Pathify';

  @override
  String get profileSectionSupport => 'Support & settings';

  @override
  String get profileMyRecommendations => 'My Recommendations';

  @override
  String get profilePlacementSurvey => 'Placement Survey';

  @override
  String get profileCompareColleges => 'Compare Colleges';

  @override
  String get profileExploreUniversities => 'Explore Universities';

  @override
  String get profileSearchColleges => 'Search Colleges';

  @override
  String get profileSendFeedback => 'Send Feedback';

  @override
  String get profileChangePassword => 'Reset Password';

  @override
  String get profilePasswordResetSent =>
      'Password reset email sent. Check your inbox.';

  @override
  String get profileSchool => 'School';

  @override
  String get profileCity => 'City';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileMemberSince => 'Member since';

  @override
  String get profileNotSet => 'Not set';

  @override
  String get profileFavoritesEmpty =>
      'No favorites yet. Explore universities and tap the bookmark icon to save them here.';

  @override
  String get profileSavedStoriesEmpty =>
      'No saved stories yet. Bookmark stories in Community to see them here.';

  @override
  String get profileBrowseStories => 'Browse stories';

  @override
  String get profileFavoriteUniversity => 'University';

  @override
  String get profileViewAll => 'View all';

  @override
  String get profileRetakeSurvey => 'Retake survey';

  @override
  String get profileViewRecommendations => 'View recommendations';

  @override
  String get profileStartSurvey => 'Start survey';

  @override
  String get collegeTitle => 'College';

  @override
  String get collegeNotFound => 'College not found.';

  @override
  String get aboutProgram => 'About Program';

  @override
  String get programs => 'Programs';

  @override
  String get seeAll => 'See All';

  @override
  String get accreditations => 'Accreditations';

  @override
  String get campuses => 'Campuses';

  @override
  String get futureJobs => 'Future Jobs';

  @override
  String get studentsSuffix => '+Students';

  @override
  String get statPrograms => 'Programs';

  @override
  String get statStudents => 'Students';

  @override
  String get statEmployment => 'Employment';

  @override
  String get compare => 'Compare';

  @override
  String get applyNow => 'Apply Now';

  @override
  String allProgramsTitle(Object name) {
    return 'All Programs — $name';
  }

  @override
  String futureJobsTitle(Object name) {
    return 'Future Jobs — $name';
  }

  @override
  String get programLevelMaster => 'Master';

  @override
  String get programLevelPhd => 'PhD';

  @override
  String get programLevelProfessional => 'Professional';

  @override
  String get programLevelBachelor => 'Bachelor';

  @override
  String yearsCount(Object count) {
    return '$count years';
  }

  @override
  String growthLabel(Object value) {
    return '+$value growth';
  }

  @override
  String get universityTitle => 'University';

  @override
  String get universityNotFound => 'University not found.';

  @override
  String get institutionNotFound => 'Institution not found.';

  @override
  String get signInToFavoriteUniversity =>
      'Sign in to save this university to favorites.';

  @override
  String get favoriteUpdateError => 'Could not update favorite.';

  @override
  String get about => 'About';

  @override
  String get facultiesColleges => 'Faculties & Colleges';

  @override
  String get internationalRanking => 'International Ranking';

  @override
  String get visitOfficialWebsite => 'Visit Official Website';

  @override
  String get factLocation => 'Location';

  @override
  String get factFounded => 'Founded';

  @override
  String get factType => 'Type';

  @override
  String get factCountry => 'Country';

  @override
  String get internshipTitle => 'Internship';

  @override
  String get listingNotFound => 'Listing not found.';

  @override
  String get overview => 'Overview';

  @override
  String get communityStoriesTitle => 'Community Stories';

  @override
  String get communityStoriesSubtitle =>
      'Inspiring stories from our community members';

  @override
  String get offlineContent => 'Showing offline content.';

  @override
  String get storySavedError => 'Could not update saved.';

  @override
  String get storyShareSuffix => 'Read more on Pathify!';

  @override
  String get careerInsightsTitle => 'Career Insights';

  @override
  String get careerInsightsSubtitle =>
      'Learn from industry experts and leaders';

  @override
  String get insightNotFound => 'Insight not found.';

  @override
  String get searchScreenTitle => 'Search';

  @override
  String get searchHint => 'Search colleges, institutions...';

  @override
  String get popularSearches => 'Popular Searches';

  @override
  String get searchTermEngineering => 'Engineering';

  @override
  String get searchTermMaritime => 'Maritime';

  @override
  String get searchTermAI => 'AI';

  @override
  String get searchTermMedicine => 'Medicine';

  @override
  String get searchTermBusiness => 'Business';

  @override
  String get noResultsTitle => 'No matches';

  @override
  String get noResultsBody =>
      'Try another keyword or browse universities from home.';

  @override
  String get resultAaastmtCollege => 'AASTMT College';

  @override
  String get resultArabInstitution => 'Arab Region Institution';

  @override
  String get compareTitle => 'Compare Colleges';

  @override
  String get compareClearAll => 'Clear All';

  @override
  String get compareAddCollege => 'Add College';

  @override
  String get compareMaxThree => 'Maximum 3 colleges';

  @override
  String get compareEmptyTitle => 'Compare up to 3 colleges\nside by side';

  @override
  String get compareEmptySubtitle =>
      'Tap \"+ Add College\" to start\ncomparing programs, tuition, and more.';

  @override
  String get comparePickCollege => 'Pick a college';

  @override
  String get compareFinancialEstimate => 'Tuition (EGP/yr est.)';

  @override
  String get surveyIntro =>
      'Please complete this survey so we can learn more about you and help match you with the faculty that suits you best.';

  @override
  String get surveyAnswerRequired => 'Please enter an answer to continue.';

  @override
  String surveyMaxChars(Object max) {
    return 'Answer must be $max characters or fewer.';
  }

  @override
  String get surveyNumbersOnly => 'Please use numbers only.';

  @override
  String get surveyAgeRealistic => 'Please enter a realistic age (10–120).';

  @override
  String get surveyBudgetPositive =>
      'Please enter a positive budget amount (numbers only).';

  @override
  String get surveyValidDecimal =>
      'Please enter a valid number (e.g. 3.6 or 85).';

  @override
  String get surveyGradeRange => 'Enter a GPA or grade between 0 and 100.';

  @override
  String get surveySelectOption => 'Please select an option.';

  @override
  String get surveySelectListedSingle =>
      'Please select one of the listed options.';

  @override
  String get surveySelectMulti => 'Please select at least one option.';

  @override
  String get surveyOnlyListedMulti =>
      'Please only choose from the listed options.';

  @override
  String get surveySaveError =>
      'Could not save. Check your connection and try again.';

  @override
  String surveyQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get surveyPrevious => 'Previous';

  @override
  String get surveySubmit => 'Submit survey';

  @override
  String get surveyAnswerHint => 'Start typing your answer here…';

  @override
  String surveyCharCount(Object used, Object max) {
    return '$used / $max characters';
  }

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackLoginRequired => 'Please log in to send feedback.';

  @override
  String get feedbackThankYou => 'Thank you — your feedback was sent.';

  @override
  String get feedbackSendError => 'Could not send feedback. Try again.';

  @override
  String get exploreUniversitiesTitle => 'Explore Universities';

  @override
  String get exploreInternshipsTitle => 'Internships';

  @override
  String get recommendationsMissingDataTitle => 'Survey required';

  @override
  String get recommendationsMissingDataBody =>
      'Complete the placement survey first to see personalized recommendations.';

  @override
  String get recommendationsGoSurvey => 'Take survey';

  @override
  String get recommendationsTitle => '🏆 Your Recommendations';

  @override
  String get recommendationsSubtitle => 'Based on your survey';

  @override
  String get recommendationsOfflineBanner =>
      'Sample recommendations — complete the survey for personalised matches';

  @override
  String get recommendationsShareTooltip => 'Share Results';

  @override
  String get recommendationsLoadingTitle => 'Analysing your profile...';

  @override
  String get recommendationsLoadingSubtitle => 'This may take a few seconds';

  @override
  String get recommendationsLoadError => 'Could not load recommendations';

  @override
  String recommendationsConfidence(Object pct) {
    return '$pct% match';
  }

  @override
  String get recommendationsExploreCollege => 'Explore College';

  @override
  String get recommendationsRetake => 'Retake Survey';

  @override
  String get recommendationsShare => 'Share Results';

  @override
  String get chatbotTitle => 'Pathify Assistant';

  @override
  String get chatbotClearTooltip => 'Clear chat';

  @override
  String get chatbotOfflineBanner =>
      'Sign in to use live AI, or ask anything — offline college data still works.';

  @override
  String get chatbotGreeting =>
      'Hi! I\'m Pathify Assistant 🎓 I can help you explore AASTMT colleges, understand admission requirements, discover career paths, and find the right program for you. What would you like to know?';

  @override
  String get chatbotInputHint => 'Ask about colleges or careers…';

  @override
  String get chatbotSignInBanner =>
      'Sign in to save your chat history across sessions.';

  @override
  String get chatbotLoadingHistory => 'Loading your conversation…';

  @override
  String get chatbotToday => 'Today';

  @override
  String get chatbotYesterday => 'Yesterday';

  @override
  String get chatbotStatusOnline => 'AI ready';

  @override
  String get chatbotStatusOffline => 'Offline knowledge base';

  @override
  String get chatbotStatusThinking => 'Thinking…';

  @override
  String get chatbotReferenceButtonTooltip => 'Reference Pathify data';

  @override
  String get chatbotReferencePickerTitle => 'Reference from Pathify';

  @override
  String get chatbotReferenceSearchHint =>
      'Search colleges, universities, internships…';

  @override
  String get chatbotReferenceEmpty => 'No matches — try another name';

  @override
  String get chatbotSourcesLabel => 'Sources in Pathify';

  @override
  String get chatbotAttachedLabel => 'Asking about';

  @override
  String get chatbotClearAttachment => 'Clear topic';

  @override
  String get exploreTileSubtitle => 'Browse featured colleges';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get welcomeSubtitle => 'Plan your university journey with confidence.';

  @override
  String get welcomeHaveAccountPrefix => 'If you already have an account, ';

  @override
  String get welcomeLogInLink => 'Log in';

  @override
  String get readArticle => 'Read article';

  @override
  String get couldNotOpenLink => 'Could not open link.';

  @override
  String get surveyTitle => 'survey';

  @override
  String get compareCategory => 'Category';

  @override
  String get compareCollegeName => 'College Name';

  @override
  String get compareFounded => 'Founded';

  @override
  String get compareCampuses => 'Campuses';

  @override
  String get compareStudentsEst => 'Students Est.';

  @override
  String get compareEmploymentPct => 'Employment %';

  @override
  String get compareTuitionEgp => 'Tuition (EGP/yr)';

  @override
  String get compareAdmissionMin => 'Admission Min%';

  @override
  String get compareAccreditations => 'Accreditations';

  @override
  String get compareContact => 'Contact';

  @override
  String get compareSelectCollege => 'Select a College';

  @override
  String get compareSearchColleges => 'Search colleges...';

  @override
  String get searchFindCollegesTitle => 'Find Colleges & Institutions';

  @override
  String get searchFindCollegesBody =>
      'Search across AASTMT colleges and\nArab institutions by name or country.';

  @override
  String searchNoResultsFor(Object query) {
    return 'No results for \"$query\"';
  }

  @override
  String get searchTryDifferentKeywords =>
      'Try different keywords or browse\nusing the tabs above.';

  @override
  String get searchAaastmtColleges => 'AASTMT Colleges';

  @override
  String get searchArabInstitutions => 'Arab Institutions';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingPage1Tag => 'Discover';

  @override
  String get onboardingPage1Title => 'Find the\nright university';

  @override
  String get onboardingPage1Body =>
      'Browse curated programs across top universities and filter by what actually matters to you — faculty, location, language and more.';

  @override
  String get onboardingPage2Tag => 'Decide';

  @override
  String get onboardingPage2Title => 'Compare faculties\nside-by-side';

  @override
  String get onboardingPage2Body =>
      'See programs next to each other in seconds. Tuition, fields of study and outcomes — no more juggling 12 browser tabs.';

  @override
  String get onboardingPage3Tag => 'Grow';

  @override
  String get onboardingPage3Title => 'Insights from\nreal students';

  @override
  String get onboardingPage3Body =>
      'Learn from career stories, expert tips and community reviews so your next decision is data-backed and human-real.';

  @override
  String get feedbackYourFeedback => 'Your feedback';

  @override
  String get feedbackTellUs => 'Tell us what you think';

  @override
  String feedbackSharingAs(Object name) {
    return 'Sharing as $name';
  }

  @override
  String get feedbackRating => 'Rating';

  @override
  String get feedbackReviewHint => 'Your review*';

  @override
  String get feedbackReviewMinLength => 'Please write at least 10 characters';

  @override
  String get feedbackSending => 'Sending...';

  @override
  String get feedbackSubmit => 'Submit feedback';

  @override
  String get exploreUniversitiesSubtitle =>
      'Discover colleges and compare options';

  @override
  String get exploreNoColleges => 'No colleges available.';

  @override
  String get exploreTabAastmt => '🏛️  Arab Academy';

  @override
  String get exploreTabArabUniversities => '🌍  Arab Universities';

  @override
  String get exploreNoInstitutionsForCountry =>
      'No institutions found for this country.';

  @override
  String exploreFoundedEst(Object year) {
    return 'Est. $year';
  }

  @override
  String get exploreInternshipsSubtitle =>
      'Explore opportunities from top companies';

  @override
  String get exploreInternshipsOffline => 'Showing offline listings.';

  @override
  String get exploreInternshipsHero => 'Find Your Perfect Internship';

  @override
  String get insightNoContent =>
      'No detailed content available for this insight yet.';

  @override
  String get insightShareThis => 'Share this Insight';

  @override
  String get insightShareVia => 'Shared via Pathify';

  @override
  String get recommendationsShareIntro => 'My Pathify College Recommendations:';

  @override
  String recommendationsShareLine(int rank, Object college, Object pct) {
    return '$rank. $college — $pct% match';
  }

  @override
  String get recommendationsShareFooter => 'Discover yours at pathify.app';

  @override
  String get emDash => '—';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get reviewsEmpty =>
      'No reviews yet. Be the first to share your experience!';

  @override
  String get reviewsSignInToReview => 'Sign in to write a review';

  @override
  String get reviewsWriteReview => 'Write a Review';

  @override
  String get reviewsRating => 'Rating';

  @override
  String get reviewsYourReview => 'Your review*';

  @override
  String get reviewsSubmit => 'Submit Review';

  @override
  String get reviewsMinLength => 'Please write at least 10 characters';

  @override
  String get reviewsProfanity =>
      'Your review contains inappropriate language. Please revise it.';

  @override
  String get reviewsSubmittedPending =>
      'Review submitted! It will appear after admin approval.';

  @override
  String get reviewsSubmitError => 'Could not submit review. Try again.';

  @override
  String get reviewsAlreadyReviewed => 'You\'ve already reviewed this.';

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get adminPendingReviews => 'Pending Reviews';

  @override
  String get adminNoPendingReviews => 'No pending reviews — all caught up!';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminReject => 'Reject';

  @override
  String get adminRejectReview => 'Reject Review';

  @override
  String get adminRejectReason => 'Reason (optional)';

  @override
  String get adminAccessDenied => 'Access denied. Admins only.';

  @override
  String get profileRoleStudent => 'Student';

  @override
  String get profileRoleReviewer => 'Reviewer';

  @override
  String get profileRoleUniAdmin => 'Uni Admin';

  @override
  String get profileRoleSystemAdmin => 'System Admin';

  @override
  String get profileAdminDashboard => 'Admin Dashboard';

  @override
  String get qaTitle => 'Questions & Answers';

  @override
  String get qaEmpty => 'No answered questions yet. Ask the first one!';

  @override
  String get qaSignInToAsk => 'Sign in to ask a question';

  @override
  String get qaAskQuestion => 'Ask a Question';

  @override
  String get qaYourQuestion => 'Your question*';

  @override
  String get qaSubmit => 'Submit Question';

  @override
  String get qaMinLength => 'Please write at least 10 characters';

  @override
  String get qaSubmittedPending =>
      'Question submitted! An admin will answer soon.';

  @override
  String get qaSubmitError => 'Could not submit question. Try again.';

  @override
  String get adminPendingQuestions => 'Pending Questions';

  @override
  String get adminNoPendingQuestions => 'No pending questions.';

  @override
  String get adminAnswerQuestion => 'Answer Question';

  @override
  String get adminYourAnswer => 'Your answer';

  @override
  String get adminSubmitAnswer => 'Submit Answer';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications yet.';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileNotificationPrefs => 'Notification preferences';

  @override
  String get profileEssentialAlerts => 'Essential alerts (deadlines)';

  @override
  String get profileMarketingAlerts => 'Tips & updates';

  @override
  String get profileExportData => 'Export my data';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteConfirmTitle => 'Delete account?';

  @override
  String get profileDeleteConfirmBody =>
      'This permanently removes your profile, favorites, and chat history. This cannot be undone.';

  @override
  String get profileDeleteSuccess => 'Account deleted.';

  @override
  String get profileDeleteError =>
      'Could not delete account. Try signing in again.';

  @override
  String get profileVerifyEmailBanner =>
      'Verify your email to unlock all features.';

  @override
  String get profileResendVerification => 'Resend verification';

  @override
  String get profileVerificationSent => 'Verification email sent.';

  @override
  String get profileExportSuccess => 'Data exported — choose where to save.';

  @override
  String get profileSectionPrivacy => 'Privacy & data';

  @override
  String get homeSubscribeSaved =>
      'Interest saved! We\'ll notify you about matching programs.';

  @override
  String get homeSubscribeSignIn => 'Sign in to save your faculty interest.';

  @override
  String get financialEstimateTitle => 'Estimated Yearly Cost';

  @override
  String get financialEstimateUnavailable => 'Data Currently Unavailable';

  @override
  String financialEstimateCity(Object city) {
    return 'Based on $city living costs';
  }

  @override
  String get financialTuition => 'Tuition';

  @override
  String get financialLiving => 'Living expenses';

  @override
  String get financialTransport => 'Transport';

  @override
  String get financialTotalYearly => 'Total (est.)';

  @override
  String get searchFilters => 'Filters';

  @override
  String get searchFilterCity => 'City';

  @override
  String get searchFilterCityHint => 'e.g. Alexandria';

  @override
  String get searchFilterTuitionMin => 'Min tuition (EGP)';

  @override
  String get searchFilterTuitionMax => 'Max tuition (EGP)';

  @override
  String get searchFilterLanguage => 'Language';

  @override
  String get searchFilterApply => 'Apply filters';

  @override
  String get searchFilterClear => 'Clear';

  @override
  String get searchFilterLanguageAny => 'Any';

  @override
  String get searchFilterLanguageEn => 'English';

  @override
  String get searchFilterLanguageAr => 'Arabic';

  @override
  String get careerDataUnavailable =>
      'Data Currently Unavailable — labor market data for this program has not yet been published. Check back after the next data refresh.';

  @override
  String get careerJobTitles => 'Job Titles';

  @override
  String get careerSalaryBand => 'Salary Range (EGP / month)';

  @override
  String get careerEntryLevel => 'Entry level (0–2 yrs)';

  @override
  String get careerMidCareer => 'Mid-career (3–7 yrs)';

  @override
  String get careerEmploymentRate => 'Graduate employment rate';

  @override
  String get careerFutureTrends => 'Future Trends';

  @override
  String get careerDataSources => 'Data sources';

  @override
  String get demandHigh => 'High Demand';

  @override
  String get demandMedium => 'Medium Demand';

  @override
  String get demandLow => 'Low Demand';

  @override
  String get financialCityLabel => 'Campus city';

  @override
  String financialTotalProgram(int years) {
    return 'Total ($years-yr program)';
  }

  @override
  String get careerLaborMarketTab => 'Labor Market';

  @override
  String get careerGuidesTab => 'Guides';

  @override
  String get careerBrowseSubtitle =>
      'Browse AASTMT programs by demand and salary outlook';

  @override
  String get careerFilterAll => 'All fields';

  @override
  String get careerNoProgramsForFilter =>
      'No programs match this demand level. Try another filter or view all fields.';

  @override
  String get adminCareerDataGaps => 'Career Data Gaps';

  @override
  String get adminNoCareerDataGaps =>
      'All seeded programs have career data or are correctly marked unavailable.';

  @override
  String get adminViewProgram => 'View program';
}
