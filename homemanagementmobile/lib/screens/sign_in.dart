import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../google/google_login.dart';
import '../widgets.dart';

/// Welcome image with the login: stacked on phones, side by side on wide screens.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  static const _wideLayout = 800.0;
  static const _cornerRadius = 28.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, size) {
          if (size.maxWidth >= _wideLayout) {
            return Row(
              children: [
                const Expanded(child: SizedBox.expand(child: _WelcomeImage())),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(40),
                      child: const _Login(),
                    ),
                  ),
                ),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  // Whole pixels, or a faint line shows below the image
                  height: (size.maxHeight * 0.45).roundToDouble(),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const _WelcomeImage(),
                      // Rounds the top of the login area over the image
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          height: _cornerRadius,
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(_cornerRadius),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: const _Login(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WelcomeImage extends StatelessWidget {
  const _WelcomeImage();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/welcome.jpg',
      fit: BoxFit.cover,
      // Keeps the faces in view when the picture is cropped
      alignment: const Alignment(0, -0.7),
      semanticLabel: 'A happy homeowner with a home services professional',
    );
  }
}

class _Login extends StatefulWidget {
  const _Login();

  @override
  State<_Login> createState() => _LoginState();
}

class _LoginState extends State<_Login> {
  StreamSubscription<GoogleSignInAuthenticationEvent>? _events;
  bool? _googleReady;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startGoogle();
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  Future<void> _startGoogle() async {
    var ready = false;
    try {
      await initializeGoogle();
      if (!mounted) return;
      _events = GoogleSignIn.instance.authenticationEvents.listen(
        _onGoogleEvent,
        onError: _onGoogleError,
      );
      ready = true;
    } catch (_) {
      // The button says it's unavailable; the preview still works
    }
    if (mounted) setState(() => _googleReady = ready);
  }

  Future<void> _onGoogleEvent(GoogleSignInAuthenticationEvent event) async {
    if (event is! GoogleSignInAuthenticationEventSignIn || _busy) return;
    setState(() => _busy = true);
    try {
      final idToken = event.user.authentication.idToken;
      if (idToken == null) throw StateError('No ID token from Google');
      await AppScope.of(context).signIn(idToken);
    } catch (error) {
      if (mounted) showError(context, error);
    }
    if (mounted) setState(() => _busy = false);
  }

  void _onGoogleError(Object error) {
    final canceled =
        error is GoogleSignInException &&
        error.code == GoogleSignInExceptionCode.canceled;
    if (!canceled && mounted) showError(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final notice = AppScope.of(context).notice;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/logo.jpg',
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  'HandyNeighbour',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Your home, our priority',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your home, book an inspection and keep track of every visit.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: muted),
          ),
          const SizedBox(height: 28),
          if (notice != null) ...[
            Text(
              notice,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            height: 52,
            child: Center(
              child: _busy || _googleReady == null
                  ? const CircularProgressIndicator()
                  : _googleReady!
                  ? const GoogleButton()
                  : const FilledButton(
                      onPressed: null,
                      child: Text('Google login is unavailable'),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : AppScope.of(context).startPreview,
            child: const Text('Try the preview'),
          ),
          const SizedBox(height: 12),
          Text(
            'Homes and bookings in the preview are not saved.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}
