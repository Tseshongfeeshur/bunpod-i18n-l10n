import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:bunpod/bunpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';

class PlayerHandler extends BaseAudioHandler with SeekHandler {
  PlayerHandler({
    AudioPlayer? player,
    this.retryDelay = const Duration(seconds: 1),
    this.bufferingTimeout = const Duration(seconds: 45),
  }) : _player = player ?? AudioPlayer() {
    _subscriptions = [
      _player.playbackEventStream.listen((event) {
        if (event.errorCode != null) {
          _recover('player error ${event.errorCode}');
        }
        _broadcast();
      }),
      _player.playingStream.listen((playing) {
        // Audio-focus interruptions and headphone removal also pause the player.
        if (!playing) _cancelRecovery();
        _broadcast();
      }),
      _player.durationStream.listen(_updateDuration),
      _player.positionStream.listen((_) => position),
      _player.errorStream.listen(
        (error) => _recover('player error ${error.code}'),
      ),
    ];
  }

  static const int _maxRetries = 3;

  final AudioPlayer _player;
  final Duration retryDelay;
  final Duration bufferingTimeout;
  late final List<StreamSubscription<dynamic>> _subscriptions;
  Timer? _bufferingTimer;
  bool _recovering = false;
  bool _disposed = false;
  int _generation = 0;
  Duration? _seekTarget;
  Duration _position = Duration.zero;
  Uri? _url;

  static Future<PlayerHandler> init() async {
    final AudioSession session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());

    final handler = await AudioService.init(
      builder: PlayerHandler.new,
      config: AudioServiceConfig(
        androidNotificationChannelId: 'app.bunpod.playback',
        androidNotificationChannelName: AppLocalization.current.playback,
        androidNotificationOngoing: true,
        rewindInterval: Duration(seconds: 10),
        fastForwardInterval: Duration(seconds: 10),
      ),
    );
    handler._subscriptions.add(
      AudioService.asyncError.listen((error) {
        // Platform publication failures otherwise disappear into an unobserved
        // stream, even though the in-app player can keep producing audio.
        logarte.log('Android media service error: $error');
        debugPrint('BunPod media service error: $error');
      }),
    );
    return handler;
  }

  Stream<Duration> get positionStream => _player.positionStream;

  /// The last position of a loaded episode. After an error the player goes
  /// idle and reports zero, which would overwrite the saved progress. While
  /// loading it isn't settled yet either.
  Duration get position {
    if (_player.processingState case .ready || .buffering || .completed) {
      _position = _player.position;
    }

    return _position;
  }

  Duration? get duration => _player.duration;

  Stream<PositionDiscontinuity> get seeks => _player.positionDiscontinuityStream
      .where((event) => event.reason == PositionDiscontinuityReason.seek);

  Future<void> load(Episode episode) async {
    _cancelRecovery();
    mediaItem.add(
      MediaItem(
        id: '${episode.id}',
        title: episode.title ?? '',
        artist: episode.channel?.title,
        artUri: Uri.tryParse(episode.cover),
        duration: episode.total > Duration.zero ? episode.total : null,
      ),
    );

    final Duration? start = episode.completed == true ? null : episode.listened;
    _position = start ?? Duration.zero;
    final Uri url = Uri.parse(episode.audioUrl ?? '');
    _url = url;

    await _player.setAudioSource(
      AudioSource.uri(url),
      initialPosition: start,
    );
  }

  /// Keep the foreground service alive while a transient stream error is
  /// reloaded. Publishing idle here would stop AudioService and its wake lock.
  void _recover(String reason) {
    final Uri? url = _url;
    if (_disposed || _recovering || url == null || !_player.playing) return;
    _recovering = true;
    _bufferingTimer?.cancel();
    _bufferingTimer = null;
    final int generation = _generation;
    logarte.log(
      'playback recovery started: $reason at ${_position.inSeconds}s',
    );
    _broadcast();
    unawaited(_retry(url, generation));
  }

  bool _canRecover(int generation) =>
      !_disposed && _recovering && generation == _generation && _player.playing;

  Future<void> _retry(Uri url, int generation) async {
    for (int attempt = 1; attempt <= _maxRetries; attempt++) {
      await Future<void>.delayed(retryDelay * attempt);
      if (!_canRecover(generation)) return;
      try {
        await _player
            .setAudioSource(
              AudioSource.uri(url),
              initialPosition: _position,
            )
            .timeout(bufferingTimeout);
        if (!_canRecover(generation)) return;
        _recovering = false;
        logarte.log('playback recovery succeeded after $attempt attempt(s)');
        _broadcast();
        // play() completes only when playback ends; never await it in retries.
        unawaited(
          _player.play().catchError((Object error) {
            logarte.log('playback resume failed: $error');
            if (generation == _generation && !_disposed) {
              _recover('resume failed');
            }
          }),
        );
        return;
      } catch (error) {
        // Both streams and the load Future can report the same failure.
        // Only this loop advances attempts; stream callbacks cannot overlap it.
        logarte.log('playback recovery attempt $attempt failed: $error');
      }
    }
    if (!_canRecover(generation)) return;
    logarte.log('playback recovery exhausted');
    await pause();
  }

  void _cancelRecovery() {
    _generation++;
    _recovering = false;
    _bufferingTimer?.cancel();
    _bufferingTimer = null;
  }

  void _watchBuffering() {
    final bool waiting =
        _player.playing &&
        (_player.processingState == ProcessingState.buffering ||
            _player.processingState == ProcessingState.loading);
    if (_recovering || !waiting) {
      _bufferingTimer?.cancel();
      _bufferingTimer = null;
      return;
    }
    _bufferingTimer ??= Timer(bufferingTimeout, () {
      _bufferingTimer = null;
      _recover('buffering timed out');
    });
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() {
    _cancelRecovery();
    return _player.pause();
  }

  /// Releases the player and subscriptions when the handler is discarded.
  Future<void> dispose() async {
    _disposed = true;
    _cancelRecovery();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }

    await _player.dispose();
  }

  @override
  Future<void> seek(Duration position) {
    _seekTarget = null;

    return _player.seek(position);
  }

  @override
  Future<void> fastForward() {
    return _seekBy(AudioService.config.fastForwardInterval);
  }

  @override
  Future<void> rewind() {
    return _seekBy(-AudioService.config.rewindInterval);
  }

  /// Rapid taps stack on the last requested target rather than on the
  /// player's reported position, which lags while a seek is still settling.
  Future<void> _seekBy(Duration offset) async {
    final Duration base = _seekTarget ?? _player.position;
    final Duration duration = _player.duration ?? Duration.zero;

    Duration target = base + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (duration > Duration.zero && target > duration) target = duration;

    _seekTarget = target;
    await _player.seek(target);

    if (_seekTarget == target) _seekTarget = null;
  }

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> stop() async {
    _cancelRecovery();
    _url = null;
    await _player.stop();
    await super.stop();
  }

  void _updateDuration(Duration? duration) {
    final MediaItem? item = mediaItem.value;

    if (item != null && duration != null) {
      mediaItem.add(item.copyWith(duration: duration));
    }
  }

  void _broadcast() {
    if (_disposed) return;
    // Some failures report idle before the separate error stream fires.
    if (_player.processingState == ProcessingState.idle &&
        _player.playing &&
        _url != null &&
        !_recovering) {
      _recover('unexpected idle');
    }
    _watchBuffering();
    final bool playing = _player.playing;

    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.rewind,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.fastForward,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: _recovering
            ? AudioProcessingState.loading
            : switch (_player.processingState) {
                ProcessingState.idle => AudioProcessingState.idle,
                ProcessingState.loading => AudioProcessingState.loading,
                ProcessingState.buffering => AudioProcessingState.buffering,
                ProcessingState.ready => AudioProcessingState.ready,
                ProcessingState.completed => AudioProcessingState.completed,
              },
        playing: playing,
        updatePosition: position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
      ),
    );
  }
}
