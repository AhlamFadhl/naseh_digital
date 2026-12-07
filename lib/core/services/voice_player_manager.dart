import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Coordinates audio playback across all voice messages in a chat screen so
/// that only one voice clip plays at a time (WhatsApp-style).
class VoicePlayerManager extends ChangeNotifier {
  VoicePlayerManager([AudioPlayer? player]) : _player = player;

  AudioPlayer? _player;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _stateSub;

  String? _activeSource;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;
  bool _isLoading = false;
  double _speed = 1.0;
  bool _disposed = false;

  String? get activeSource => _activeSource;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  double get speed => _speed;

  bool isActiveSource(String source) => _activeSource == source;

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final created = AudioPlayer();
    _player = created;
    _attachListeners(created);
    return created;
  }

  void _attachListeners(AudioPlayer player) {
    _positionSub = player.positionStream.listen((pos) {
      if (_disposed) return;
      _position = pos;
      notifyListeners();
    });

    _durationSub = player.durationStream.listen((dur) {
      if (_disposed || dur == null) return;
      _duration = dur;
      notifyListeners();
    });

    _stateSub = player.playerStateStream.listen((state) {
      if (_disposed) return;
      final completed = state.processingState == ProcessingState.completed;
      _isLoading =
          state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (completed) {
        _isPlaying = false;
        _position = Duration.zero;
        unawaited(player.pause());
        unawaited(player.seek(Duration.zero));
      } else {
        _isPlaying = state.playing;
      }
      notifyListeners();
    });
  }

  Future<void> togglePlay(String source, {required bool isLocal}) async {
    if (_disposed || source.isEmpty) return;
    final player = _ensurePlayer();
    if (_positionSub == null) _attachListeners(player);

    if (_activeSource == source) {
      if (_isPlaying) {
        await player.pause();
      } else {
        await player.play();
      }
      return;
    }

    _activeSource = source;
    _position = Duration.zero;
    _duration = Duration.zero;
    _isLoading = true;
    _isPlaying = false;
    notifyListeners();

    try {
      await player.stop();
      final loadedDuration = isLocal
          ? await player.setFilePath(source)
          : await player.setUrl(source);
      if (_disposed) return;
      if (loadedDuration != null) {
        _duration = loadedDuration;
      }
      await player.setSpeed(_speed);
      await player.play();
    } catch (_) {
      if (_disposed) return;
      _isLoading = false;
      _isPlaying = false;
      _activeSource = null;
      notifyListeners();
    }
  }

  Future<void> seek(String source, Duration target) async {
    if (_disposed || _activeSource != source || _player == null) return;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (_duration > Duration.zero && target > _duration ? _duration : target);
    _position = clamped;
    notifyListeners();
    await _player!.seek(clamped);
  }

  Future<void> cycleSpeed() async {
    if (_disposed) return;
    _speed = switch (_speed) {
      1.0 => 1.5,
      1.5 => 2.0,
      _ => 1.0,
    };
    notifyListeners();
    if (_player != null) {
      await _player!.setSpeed(_speed);
    }
  }

  Future<void> stop() async {
    if (_disposed || _player == null) return;
    _isPlaying = false;
    _isLoading = false;
    _position = Duration.zero;
    _activeSource = null;
    notifyListeners();
    try {
      await _player!.stop();
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_positionSub?.cancel());
    unawaited(_durationSub?.cancel());
    unawaited(_stateSub?.cancel());
    final player = _player;
    _player = null;
    if (player != null) {
      unawaited(player.dispose());
    }
    super.dispose();
  }
}
