import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  Future<void> _signIn() async {
    try {
      await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException {
      // The login screen hears about this through authenticationEvents
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: _signIn,
      icon: const Icon(Icons.login),
      label: const Text('Continue with Google'),
    );
  }
}
