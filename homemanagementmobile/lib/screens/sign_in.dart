import 'package:material_ui/material_ui.dart';

import '../app_state.dart';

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
                      child: _Login(),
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
                    child: _Login(),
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

class _Login extends StatelessWidget {
  void _googleLogin(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Google login is coming soon. Try the preview for now.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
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
              Text(
                'ANeighbour',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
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
          FilledButton.icon(
            onPressed: () => _googleLogin(context),
            icon: const Icon(Icons.login),
            label: const Text('Continue with Google'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).clearSnackBars();
              AppScope.of(context).signIn();
            },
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
