import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olympus_tg6_manager/l10n/app_localizations.dart';
import 'package:olympus_tg6_manager/l10n/l10n.dart';
import 'package:olympus_tg6_manager/screens/demo_gallery_screen.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'demo uses actual ${locale.languageCode} resources at 200% text',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: localizationsDelegates,
            supportedLocales: L10n.all,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: child ?? const SizedBox.shrink(),
            ),
            home: const DemoGalleryScreen(),
          ),
        );
        await tester.pumpAndSettle();
        final strings = lookupAppLocalizations(locale);
        expect(find.text(strings.demoMode), findsOneWidget);
        expect(find.text(strings.demoExplanation), findsOneWidget);
        expect(find.byTooltip(strings.downloadTooltip), findsOneWidget);
        expect(find.byTooltip(strings.deleteTooltip), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
