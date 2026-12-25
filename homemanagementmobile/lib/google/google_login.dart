import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

export 'google_button_mobile.dart'
    if (dart.library.js_interop) 'google_button_web.dart';

// Client IDs are public; they only identify the app to Google
const _webClientId =
    '161896251393-aocjqeii1tkqjf41nisk571iko2sh338.apps.googleusercontent.com';
const _iosClientId =
    '161896251393-5nvg3l4gf58oddddb6ke82dm3siju9gp.apps.googleusercontent.com';

Future<void>? _initialized;

/// Google's library must be started exactly once.
Future<void> initializeGoogle() => _initialized ??= _initialize();

Future<void> _initialize() {
  if (kIsWeb) return GoogleSignIn.instance.initialize(clientId: _webClientId);
  return GoogleSignIn.instance.initialize(
    clientId: defaultTargetPlatform == TargetPlatform.iOS ? _iosClientId : null,
    serverClientId: _webClientId,
  );
}
