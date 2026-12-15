import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olympus_tg6_manager/l10n/l10n.dart';
import 'package:olympus_tg6_manager/screens/demo_gallery_screen.dart';

Future<void> openDemo(WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: localizationsDelegates,
    supportedLocales: L10n.all,
    locale: const Locale('en'),
    home: const DemoGalleryScreen(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('demo preview swipes between visible files', (tester) async {
    await openDemo(tester);
    await tester.tap(find.byIcon(Icons.wb_sunny).first);
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsOneWidget);
    final controller = tester.widget<PageView>(find.byType(PageView)).controller;
    final initial = controller?.page;
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(controller?.page, isNot(initial));
  });

  testWidgets('demo switches list and filters RAW and dates', (tester) async {
    await openDemo(tester);
    await tester.tap(find.byTooltip('List view'));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsOneWidget);
    await tester.tap(find.byTooltip('RAW / JPG'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RAW only'));
    await tester.pumpAndSettle();
    expect(find.text('DEMO_0001.JPG'), findsNothing);
    expect(find.text('DEMO_0002.ORF'), findsOneWidget);
    await tester.tap(find.byTooltip('Filter by Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byWidgetPredicate((widget) =>
          widget is PopupMenuItem<int> && widget.value == 1),
      matching: find.text('2026-12-01'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('DEMO_0002.ORF'), findsOneWidget);
    expect(find.text('DEMO_0004.ORF'), findsNothing);
  });
}
