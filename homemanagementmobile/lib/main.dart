import 'package:material_ui/material_ui.dart';

import 'api_repository.dart';
import 'app_state.dart';
import 'screens/shell.dart';
import 'screens/sign_in.dart';
import 'token_store.dart';

void main() {
  final state = AppState(ApiRepository(tokens: SecureTokenStore()));
  runApp(ANeighbourApp(state: state));
  state.restore();
}

class ANeighbourApp extends StatelessWidget {
  const ANeighbourApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          // Logging in or out starts afresh, closing any open screens
          key: ValueKey(state.signedIn),
          title: 'HandyNeighbour',
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          home: state.starting
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : state.signedIn
              ? const Shell()
              : const SignInScreen(),
        ),
      ),
    );
  }
}

const _brandBlue = Color(0xFF2563EB);

ThemeData _theme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: _brandBlue,
    brightness: brightness,
    // Match the website exactly in light mode; dark mode needs a lighter blue
    primary: brightness == Brightness.light ? _brandBlue : null,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  return ThemeData(
    colorScheme: colors,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
