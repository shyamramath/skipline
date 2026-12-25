import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart';

/// In a browser, Google only allows its own button.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  @override
  Widget build(BuildContext context) => renderButton(
    configuration: GSIButtonConfiguration(
      theme: GSIButtonTheme.filledBlue,
      size: GSIButtonSize.large,
      text: GSIButtonText.continueWith,
      shape: GSIButtonShape.rectangular,
      minimumWidth: 300,
    ),
  );
}
