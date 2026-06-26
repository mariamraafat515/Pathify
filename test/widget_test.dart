import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pathify/l10n/app_localizations.dart';
import 'package:pathify/screens/welcome_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('WelcomeScreen shows primary action', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const WelcomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final ctx = tester.element(find.byType(WelcomeScreen));
    final l10n = AppLocalizations.of(ctx)!;
    expect(find.text(l10n.letsGetStarted), findsOneWidget);
  });
}
