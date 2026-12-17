import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olympus_tg6_manager/l10n/l10n.dart';
import 'package:olympus_tg6_manager/l10n/app_localizations.dart';
import 'package:olympus_tg6_manager/screens/help_screen.dart';

void main() {
  testWidgets('help expands connection guide in each locale', (tester) async {
    for (final locale in L10n.all) {
      final strings = lookupAppLocalizations(locale);
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(locale),
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        supportedLocales: L10n.all,
        home: const HelpScreen(),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.helpConnectTitle));
      await tester.pumpAndSettle();
      expect(find.text(strings.helpConnectBody), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('privacy opens within help and loads bundled text', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: L10n.all,
      home: const HelpScreen(),
    ));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Privacy Policy'));
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.text('Camera WiFi Manager Privacy Policy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
