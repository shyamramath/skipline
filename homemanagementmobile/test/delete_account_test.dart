import 'package:aneighbour/app_state.dart';
import 'package:aneighbour/main.dart';
import 'package:aneighbour/repository.dart';
import 'package:flutter_test/flutter_test.dart';

// In its own file, because Google's library starts once per file
void main() {
  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('delete the account only after confirming', (tester) async {
    final repository = _AccountRepository();
    final state = AppState(repository);
    await tester.pumpWidget(ANeighbourApp(state: state));
    await state.signIn('google-token');
    await tester.pumpAndSettle();

    Future<void> openDialog() async {
      await tester.tap(find.byTooltip('Account'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Delete account');
      expect(find.text('Delete your account?'), findsOneWidget);
    }

    await openDialog();
    await tapText(tester, 'Keep account');
    expect(repository.attempts, 0);

    await openDialog();
    repository.fails = true;
    await tapText(tester, 'Delete account');
    expect(state.signedIn, isTrue);
    expect(find.textContaining('Something went wrong'), findsOneWidget);

    repository.fails = false;
    await tapText(tester, 'Delete account');
    expect(repository.attempts, 2);
    expect(find.text('Your account has been deleted.'), findsOneWidget);
    expect(find.text('Try the preview'), findsOneWidget);
  });
}

class _AccountRepository extends SampleRepository {
  bool fails = false;
  int attempts = 0;

  @override
  bool get hasAccount => true;

  @override
  Future<void> deleteAccount() async {
    attempts++;
    if (fails) throw Exception('offline');
  }
}
