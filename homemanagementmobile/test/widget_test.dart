import 'package:aneighbour/app_state.dart';
import 'package:aneighbour/main.dart';
import 'package:aneighbour/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('add a home, book an inspection and see it listed', (
    tester,
  ) async {
    // A phone-sized screen, so layout overflows fail the test
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = AppState(SampleRepository());
    await tester.pumpWidget(ANeighbourApp(state: state));
    await tester.pumpAndSettle();
    // Google's library doesn't run in tests, and mustn't block the preview
    expect(find.text('Google login is unavailable'), findsOneWidget);

    await tapText(tester, 'Try the preview');
    expect(find.text('100 Sample Oak Ln'), findsOneWidget);

    await tapText(tester, 'Add a home');
    await tester.enterText(find.byType(TextField), 'creek');
    await tester.pumpAndSettle();
    await tapText(tester, '200 Sample Creek Dr');
    expect(find.text('Bedrooms'), findsNothing);
    expect(find.text('Sample Owner\nSecond Owner'), findsOneWidget);
    expect(find.text('Mailing address'), findsOneWidget);
    await tapText(tester, 'Add to my homes');
    expect(state.homes, hasLength(2));

    await tapText(tester, 'Schedule an inspection');
    await tapText(tester, 'Schedule inspection');
    expect(state.inspections, isEmpty, reason: 'date and time are required');

    await tapText(tester, 'Select a date');
    // Next month, so the test passes at any time of day
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tapText(tester, '15');
    await tapText(tester, 'OK');
    await tapText(tester, '9:00 AM – 12:00 PM');
    await tapText(tester, 'Roof');
    await tapText(tester, 'Schedule inspection');
    expect(find.text('Your inspection is scheduled!'), findsOneWidget);
    expect(
      find.text('General, HVAC, Plumbing, Electrical, Pest Control'),
      findsOneWidget,
    );

    await tapText(tester, 'View my inspections');
    expect(find.text('Scheduled'), findsOneWidget);
    expect(state.inspections, hasLength(1));

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete account'), findsNothing);
    await tapText(tester, 'Sign out');
    expect(find.text('Try the preview'), findsOneWidget);
  });
}
