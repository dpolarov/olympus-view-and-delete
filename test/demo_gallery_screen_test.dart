import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olympus_tg6_manager/screens/demo_gallery_screen.dart';

void main() {
  testWidgets('demo supports simulated download and confirmed deletion',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DemoGalleryScreen()));
    expect(find.text('Demo mode'), findsOneWidget);
    expect(find.text('DEMO_0001.JPG'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    await tester.tap(find.byTooltip('Download'));
    await tester.pump();
    expect(find.text('Simulated download complete'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('DEMO_0001.JPG'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('DEMO_0001.JPG'), findsNothing);
  });
}
