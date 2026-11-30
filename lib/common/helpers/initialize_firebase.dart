import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase powers optional remote update checks, not podcast playback.
/// A self-built app may omit Firebase entirely.
Future<bool> initializeOptionalFirebase({
  required FirebaseOptions? options,
  Future<void> Function(FirebaseOptions options)? initialize,
}) async {
  if (options == null) return false;

  try {
    if (initialize != null) {
      await initialize(options);
    } else {
      await Firebase.initializeApp(options: options);
    }
    return true;
  } catch (error, stackTrace) {
    // Optional services must not prevent access to the local library.
    debugPrint('Optional Firebase initialization failed: $error\n$stackTrace');
    return false;
  }
}
