import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quadfit_fitness/app.dart';
import 'package:quadfit_fitness/core/routes.dart';

Future<void> showPage(
  WidgetTester tester,
  QuadPage page, {
  Size size = const Size(411, 731),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(QuadFitApp(initialPage: page, preview: true));
  await tester.pumpAndSettle();
}

void main() {
  for (final page in QuadPage.values) {
    testWidgets('${page.name} renders at the design viewport', (tester) async {
      await showPage(tester, page);
      expect(find.byType(Scaffold), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('login validates and opens the dashboard', (tester) async {
    await showPage(tester, QuadPage.login);
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'demo@example.com');
    await tester.enterText(fields.at(1), 'quadfit123');
    await tester.ensureVisible(find.text('LOGIN'));
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Activities'), findsOneWidget);
  });

  testWidgets('a scheduled workout appears in Training', (tester) async {
    await showPage(tester, QuadPage.workout);
    await tester.tap(find.text('See Calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ADD PROGRAM'));
    await tester.pumpAndSettle();
    expect(find.text('Add Training Success'), findsOneWidget);
    await tester.tap(find.text('GO TO TRAINING'));
    await tester.pumpAndSettle();
    expect(find.text('Stability Ball Workout'), findsOneWidget);
  });

  testWidgets('birth and gender sheets return a selection to the form', (
    tester,
  ) async {
    await showPage(tester, QuadPage.personal);
    await tester.tap(find.text('Date of Birth'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SELECT'));
    await tester.pumpAndSettle();
    expect(find.text('16 Oct 1989'), findsOneWidget);
    await tester.tap(find.text('Gender'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Female'));
    await tester.tap(find.text('SELECT'));
    await tester.pumpAndSettle();
    expect(find.text('Female'), findsOneWidget);
  });

  testWidgets('player can start, pause, and switch exercises', (tester) async {
    await showPage(tester, QuadPage.start);
    await tester.tap(find.byTooltip('Begin Workout'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsOneWidget);
    await tester.tap(find.byTooltip('Next exercise'));
    await tester.pumpAndSettle();
    expect(find.text('01:00'), findsOneWidget);
  });

  testWidgets('training cards fit a narrower device', (tester) async {
    await showPage(tester, QuadPage.training, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
  });
}
