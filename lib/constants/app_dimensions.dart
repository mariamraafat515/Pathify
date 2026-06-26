class AppDimensions {
  // Padding & Margins
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 28.0;
  static const double paddingXLarge = 32.0;

  // Sizing
  static const double buttonHeight = 56.0;
  static const double fieldHeight = 50.0;
  static const double logoSize = 110.0;

  /// Splash: wide responsive logo; PNG is transparent — sits on [AppColors.bgLight].
  static const double logoSplashMinWidth = 300.0;
  static const double logoSplashMaxWidth = 460.0;
  static const double logoSplashWidthFactor = 0.88;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 30.0;
  static const double radiusXLarge = 32.0;

  // Icon sizes
  static const double iconSmall = 18.0;
  static const double iconMedium = 20.0;
  static const double iconLarge = 32.0;

  // Text sizes
  static const double textSmall = 13.0;
  static const double textBody = 15.0;
  static const double textButton = 17.0;
  static const double textTitle = 34.0;
  static const double textHeading = 36.0;

  // Animation (splash timings live in [SplashScreen])
  static const Duration splashDelay = Duration(seconds: 3);

  // Blob header
  static const double blobHeaderHeight = 280.0;
}
