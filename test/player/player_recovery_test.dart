import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:bunpod/features/feed/models/episode.dart';
import 'package:bunpod/features/player/services/player_handler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

/// Native-player events are controlled explicitly, without network or codecs.
class FakePlayer implements AudioPlayer {
  final events = StreamController<PlaybackEvent>.broadcast(sync: true);
  final playingEvents = StreamController<bool>.broadcast(sync: true);
  final errors = StreamController<PlayerException>.broadcast(sync: true);
  final positions = StreamController<Duration>.broadcast(sync: true);
  final loads = <({Uri uri, Duration? position})>[];
  int failuresLeft = 0;
  int playCalls = 0;
  Completer<Duration?>? pendingLoad;
  bool _playing = false;
  ProcessingState _state = ProcessingState.idle;
  Duration _position = Duration.zero;

  @override
  bool get playing => _playing;
  @override
  ProcessingState get processingState => _state;
  @override
  Duration get position => _position;
  @override
  Duration get bufferedPosition => _position;
  @override
  Duration? get duration => const Duration(hours: 1);
  @override
  double get speed => 1;
  @override
  Stream<PlaybackEvent> get playbackEventStream => events.stream;
  @override
  Stream<bool> get playingStream => playingEvents.stream;
  @override
  Stream<PlayerException> get errorStream => errors.stream;
  @override
  Stream<Duration> get positionStream => positions.stream;
  @override
  Stream<Duration?> get durationStream => const Stream.empty();

  void state(ProcessingState state, {int? errorCode}) {
    _state = state;
    events.add(PlaybackEvent(processingState: state, errorCode: errorCode));
  }

  void advance(Duration position) {
    _position = position;
    positions.add(position);
  }

  void fail({bool eventFirst = false}) {
    if (eventFirst) state(ProcessingState.idle, errorCode: 1);
    errors.add(PlayerException(1, 'network interrupted', null));
    if (!eventFirst) state(ProcessingState.idle, errorCode: 1);
    _position = Duration.zero;
  }

  @override
  Future<Duration?> setAudioSource(
    AudioSource source, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
  }) async {
    loads.add((uri: (source as UriAudioSource).uri, position: initialPosition));
    state(ProcessingState.loading);
    if (pendingLoad != null) return pendingLoad!.future;
    if (failuresLeft > 0) {
      failuresLeft--;
      fail();
      throw PlayerException(1, 'network interrupted', null);
    }
    _position = initialPosition ?? Duration.zero;
    state(ProcessingState.ready);
    return duration;
  }

  @override
  Future<void> play() async {
    playCalls++;
    _playing = true;
    playingEvents.add(true);
  }

  @override
  Future<void> pause() async {
    _playing = false;
    playingEvents.add(false);
  }

  @override
  Future<void> stop() async {
    await pause();
    state(ProcessingState.idle);
  }

  @override
  Future<void> dispose() async {
    unawaited(events.close());

    unawaited(playingEvents.close());

    unawaited(errors.close());

    unawaited(positions.close());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const first = Episode(id: 'first', audioUrl: 'https://example.com/first.mp3');
const second = Episode(
  id: 'second',
  audioUrl: 'https://example.com/second.mp3',
);

class _Clock {
  Future<void> pump([Duration duration = Duration.zero]) =>
      Future<void>.delayed(Duration(milliseconds: duration.inSeconds * 10 + 2));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakePlayer player;
  late PlayerHandler handler;

  void recoveryTest(String name, Future<void> Function(_Clock) body) {
    test(name, () async {
      final tester = _Clock();
      try {
        await body(tester);
      } finally {
        final disposal = handler.dispose();
        await tester.pump();
        await disposal;
      }
    });
  }

  Future<void> start() async {
    player = FakePlayer();

    handler = PlayerHandler(
      player: player,
      retryDelay: const Duration(milliseconds: 10),
      bufferingTimeout: const Duration(milliseconds: 450),
    );

    await handler.load(first);

    await handler.play();

    player.advance(const Duration(minutes: 12));
  }

  for (final eventFirst in [true, false]) {
    recoveryTest('keeps service active on error (event first: $eventFirst)', (
      tester,
    ) async {
      await start();
      final states = <PlaybackState>[];
      final sub = handler.playbackState.listen(states.add);
      await tester.pump();
      states.clear();
      player.fail(eventFirst: eventFirst);
      await tester.pump();
      expect(
        handler.playbackState.value.processingState,
        AudioProcessingState.loading,
      );
      expect(handler.playbackState.value.playing, isTrue);
      expect(
        handler.playbackState.value.updatePosition,
        const Duration(minutes: 12),
      );
      expect(
        states.any(
          (state) => state.processingState == AudioProcessingState.idle,
        ),
        isFalse,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(player.loads.length, 2);
      expect(player.loads.last.position, const Duration(minutes: 12));
      expect(
        handler.playbackState.value.processingState,
        AudioProcessingState.ready,
      );
      expect(player.playing, isTrue);

      await sub.cancel();
    });
  }

  recoveryTest(
    'serializes duplicate errors and bounds consecutive failed reloads',
    (tester) async {
      await start();
      player.failuresLeft = 3;
      player.fail();
      player.fail();
      await tester.pump(const Duration(seconds: 1));
      expect(player.loads.length, 2);
      await tester.pump(const Duration(seconds: 2));
      expect(player.loads.length, 3);
      await tester.pump(const Duration(seconds: 3));
      expect(player.loads.length, 4);
      expect(player.playing, isFalse);
      await tester.pump(const Duration(seconds: 20));
      expect(player.loads.length, 4);
    },
  );

  for (final action in ['pause', 'focus loss', 'stop', 'switch']) {
    recoveryTest(
      '$action cancels queued recovery without restarting old audio',
      (tester) async {
        await start();
        player.fail();
        switch (action) {
          case 'pause':
            await handler.pause();
          case 'focus loss':
            await player.pause();
          case 'stop':
            await handler.stop();
          case 'switch':
            await handler.load(second);
        }
        await tester.pump(const Duration(seconds: 10));
        expect(player.loads.length, action == 'switch' ? 2 : 1);
        expect(player.playCalls, 1);
        if (action == 'switch') {
          expect(player.loads.last.uri.path, '/second.mp3');
        }
      },
    );
  }

  recoveryTest('pause while reload is in flight prevents automatic resume', (
    tester,
  ) async {
    await start();
    player.pendingLoad = Completer<Duration?>();
    player.fail();
    await tester.pump(const Duration(seconds: 1));
    expect(player.loads.length, 2);
    await handler.pause();
    player.pendingLoad!.complete(const Duration(hours: 1));
    await tester.pump();
    expect(player.playCalls, 1);
    expect(player.playing, isFalse);
  });

  recoveryTest(
    'stuck buffering recovers without an error or foreground transition',
    (tester) async {
      await start();
      player.state(ProcessingState.buffering);
      await tester.pump(const Duration(seconds: 44));
      expect(player.loads.length, 1);
      // Repeated buffer updates must not restart the deadline.
      player.state(ProcessingState.buffering);
      await tester.pump(const Duration(seconds: 1));
      expect(
        handler.playbackState.value.processingState,
        AudioProcessingState.loading,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(player.loads.length, 2);
      expect(player.loads.last.position, const Duration(minutes: 12));
      expect(player.playing, isTrue);
    },
  );

  recoveryTest('ordinary buffering that resolves does not reload audio', (
    tester,
  ) async {
    await start();
    player.state(ProcessingState.buffering);
    await tester.pump(const Duration(seconds: 10));
    player.state(ProcessingState.ready);
    await tester.pump(const Duration(seconds: 50));
    expect(player.loads.length, 1);
  });

  recoveryTest('a hung reload times out and retries, then stops cleanly', (
    tester,
  ) async {
    await start();
    player.pendingLoad = Completer<Duration?>();
    player.fail();
    for (var attempt = 1; attempt <= 3; attempt++) {
      await tester.pump(Duration(seconds: attempt));
      expect(player.loads.length, attempt + 1);
      await tester.pump(const Duration(seconds: 45));
    }
    expect(player.playing, isFalse);
    player.pendingLoad!.complete(null);
    await tester.pump();
    expect(player.playCalls, 1);
  });
}
