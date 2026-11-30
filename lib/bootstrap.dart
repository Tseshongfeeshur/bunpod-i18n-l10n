import 'dart:async';

import 'package:bunpod/bunpod.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:material_ui/material_ui.dart';
import 'package:userorient_flutter/userorient_flutter.dart';

abstract final class Bootstrap {
  /// Always ends in [runApp]. If any launch step throws, the user gets a
  /// friendly error screen instead of a splash that never goes away.
  static Future<void> run(Widget Function() builder) async {
    final WidgetsBinding binding = WidgetsFlutterBinding.ensureInitialized();
    FlutterNativeSplash.preserve(widgetsBinding: binding);

    await LocalizedFormat.initialize();
    final preferences = await AppLocalization.initialize();
    locator.registerSingleton<LocaleCubit>(LocaleCubit(preferences));

    try {
      await _init();
    } catch (error, stackTrace) {
      logarte.log('launch failed: $error');
      logarte.log('stack trace: $stackTrace');

      runApp(const LaunchFailureApp());
      FlutterNativeSplash.remove();

      LaunchFailureReporter.report(
        error: error,
        stackTrace: stackTrace,
      ).ignore();

      return;
    }

    runApp(builder());
  }

  static Future<void> _init() async {
    ErrorWidget.builder = (details) {
      return FriendlyErrorView(
        details: details,
      );
    };

    await precacheLogos();
    await precacheFonts();

    final bool firebaseAvailable = await initializeOptionalFirebase(
      options: FirebaseConfig.currentPlatform,
    );

    UserOrient.configure(
      apiKey: AppConfig.userOrientApiKey,
      accentColor: MaterialThemes.light.colorScheme.primary,
      darkAccentColor: MaterialThemes.dark.colorScheme.primary,
      keepWatermark: true,
    );

    await setupLocator(firebaseAvailable: firebaseAvailable);
  }
}
