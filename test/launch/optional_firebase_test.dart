import 'package:bunpod/common/helpers/initialize_firebase.dart';
import 'package:bunpod/common/helpers/locator.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const options = FirebaseOptions(
    apiKey: 'test-api-key',
    appId: 'test-app',
    messagingSenderId: 'test-sender',
    projectId: 'test-project',
  );

  test(
    'unconfigured builds never call the native Firebase initializer',
    () async {
      var called = false;
      final available = await initializeOptionalFirebase(
        options: null,
        initialize: (_) async {
          called = true;
        },
      );
      expect(available, isFalse);
      expect(called, isFalse);
      expect(
        const DisabledVersionarteProvider().getDistributionManifest(),
        isNull,
      );
    },
  );

  test('configured builds enable remote checks after initialization', () async {
    FirebaseOptions? received;
    final available = await initializeOptionalFirebase(
      options: options,
      initialize: (value) async {
        received = value;
      },
    );
    expect(available, isTrue);
    expect(received, same(options));
  });

  test('Firebase failure does not abort application startup', () async {
    final available = await initializeOptionalFirebase(
      options: options,
      initialize: (_) async => throw StateError('Firebase unavailable'),
    );
    expect(available, isFalse);
  });
}
