import 'package:aneighbour/api_repository.dart';
import 'package:aneighbour/app_state.dart';
import 'package:aneighbour/main.dart';
import 'package:aneighbour/repository.dart';
import 'package:aneighbour/token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Runs on a phone or simulator: flutter test integration_test -d DEVICE
/// Bookings use sample data, so no emails are sent.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Leaves time for a screenshot to be taken from outside the app
  Future<void> show(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    debugPrint('SCREEN $name');
    await Future<void>.delayed(const Duration(seconds: 2));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('keeps a login in secure storage', (tester) async {
    final tokens = SecureTokenStore();
    final before = await tokens.read();
    addTearDown(() => before == null ? tokens.clear() : tokens.write(before));
    await tokens.write('integration-test');
    expect(await SecureTokenStore().read(), 'integration-test');
    await tokens.clear();
    expect(await tokens.read(), isNull);
  });

  testWidgets('searches addresses on the backend', (tester) async {
    final repository = ApiRepository(tokens: SecureTokenStore());
    expect(
      await repository.searchAddresses('1100 Congress Ave Austin'),
      isNotEmpty,
    );
  });

  testWidgets('add a home and book an inspection', (tester) async {
    final state = AppState(SampleRepository());
    await tester.pumpWidget(ANeighbourApp(state: state));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
    await show(tester, 'login');

    await tapText(tester, 'Try the preview');
    await show(tester, 'homes');

    await tapText(tester, 'Add a home');
    await tester.enterText(find.byType(TextField), 'creek');
    await show(tester, 'search');
    await tapText(tester, '200 Sample Creek Dr');
    await show(tester, 'details');
    await tapText(tester, 'Add to my homes');
    expect(state.homes, hasLength(2));

    await tapText(tester, 'Schedule an inspection');
    await tapText(tester, 'Select a date');
    // Next month, so the test passes at any time of day
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tapText(tester, '15');
    await tapText(tester, 'OK');
    await tapText(tester, '9:00 AM – 12:00 PM');
    await show(tester, 'schedule');
    await tapText(tester, 'Schedule inspection');
    await show(tester, 'success');
    await tapText(tester, 'View my inspections');
    expect(state.inspections, hasLength(1));
    await show(tester, 'inspections');
  });
}
