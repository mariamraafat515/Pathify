import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_locale.dart';
import 'constants/index.dart';
import 'data/deadline_alert_service.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'router/app_router.dart';
import 'utils/connectivity_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ConnectivityService.instance.init();
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleDeviceCheckProvider(),
  );
  if (kDebugMode) {
    debugPrint(
      'Pathify: Register the App Check debug token from logcat '
      '(DebugAppCheckProvider) in Firebase Console → App Check → Manage debug tokens.',
    );
  }
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const PathifyApp());
}

class PathifyApp extends StatefulWidget {
  const PathifyApp({super.key});

  @override
  State<PathifyApp> createState() => _PathifyAppState();
}

class _PathifyAppState extends State<PathifyApp> {
  @override
  void initState() {
    super.initState();
    pathifyLocale.addListener(_onLocaleChanged);
    FirebaseAuth.instance.authStateChanges().listen(_onAuthUserChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncLocaleFromFirestore(FirebaseAuth.instance.currentUser?.uid);
      DeadlineAlertService.maybeSendAdmissionDeadlineAlert();
    });
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  void _onAuthUserChanged(User? user) {
    _syncLocaleFromFirestore(user?.uid);
    if (user != null) {
      DeadlineAlertService.maybeSendAdmissionDeadlineAlert();
    }
  }

  Future<void> _syncLocaleFromFirestore(String? uid) async {
    if (uid == null) return;
    try {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final loc = doc.data()?['locale'] as String?;
      if (!mounted) return;
      if (loc == 'ar') {
        pathifyLocale.value = const Locale('ar');
      } else {
        pathifyLocale.value = const Locale('en');
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    pathifyLocale.removeListener(_onLocaleChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pathify',
      debugShowCheckedModeBanner: false,
      locale: pathifyLocale.value,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: pathifyResolveLocale,
      routerConfig: appRouter,
      builder: (context, child) {
        final isRtl = pathifyLocale.value.languageCode == 'ar';
        return Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bgLight,
        canvasColor: AppColors.bgLight,
      ),
    );
  }
}
