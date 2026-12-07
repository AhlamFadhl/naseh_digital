import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Abstraction for recording voice notes (mockable in tests).
abstract class VoiceRecorderService {
  Future<bool> hasPermission();

  /// Starts recording to a temporary `.m4a` file.
  Future<void> startRecording();

  /// Stops recording and returns the recorded file path, or `null` if none.
  Future<String?> stopRecording();

  /// Stops recording and deletes any temporary recording file.
  Future<void> cancelRecording();

  /// Stream of normalized microphone amplitudes in `0.0..1.0`.
  Stream<double> get amplitudeStream;

  Future<void> dispose();
}

/// Default [VoiceRecorderService] backed by the `record` package.
class RecordVoiceRecorderService implements VoiceRecorderService {
  RecordVoiceRecorderService([AudioRecorder? recorder])
      : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;
  String? _currentPath;
  bool _isRecording = false;
  StreamSubscription<Amplitude>? _ampSub;
  final _amplitudeController = StreamController<double>.broadcast();

  @override
  Stream<double> get amplitudeStream => _amplitudeController.stream;

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  @override
  Future<void> startRecording() async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}${Platform.pathSeparator}voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    _currentPath = path;

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: path,
    );
    _isRecording = true;

    await _ampSub?.cancel();
    _ampSub = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 80))
        .listen((amp) {
      if (_amplitudeController.isClosed) return;
      final normalized = ((amp.current + 50.0) / 50.0).clamp(0.08, 1.0);
      _amplitudeController.add(normalized);
    });
  }

  @override
  Future<String?> stopRecording() async {
    await _ampSub?.cancel();
    _ampSub = null;
    if (!_isRecording) return null;
    _isRecording = false;
    final path = await _recorder.stop();
    final resolved = path ?? _currentPath;
    _currentPath = null;
    return resolved;
  }

  @override
  Future<void> cancelRecording() async {
    await _ampSub?.cancel();
    _ampSub = null;
    final pathToDelete = _currentPath;
    _currentPath = null;
    if (_isRecording) {
      _isRecording = false;
      try {
        await _recorder.cancel();
      } catch (_) {
        try {
          await _recorder.stop();
        } catch (_) {}
      }
    }
    if (pathToDelete != null) {
      await _deleteQuietly(pathToDelete);
    }
  }

  Future<void> _deleteQuietly(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    await _ampSub?.cancel();
    _ampSub = null;
    if (_isRecording) {
      await cancelRecording();
    }
    await _amplitudeController.close();
    await _recorder.dispose();
  }
}
