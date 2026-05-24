import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../utils/audio_file_helper.dart';

class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  String? _recordingPath;
  bool _isRecording = false;

  bool get isRecording => _isRecording;
  String? get recordingPath => _recordingPath;

  Future<bool> requestPermissions() async {
    return _recorder.hasPermission();
  }

  Future<String?> startRecording() async {
    try {
      if (!await requestPermissions()) {
        return null;
      }

      const config = RecordConfig(
        encoder: AudioEncoder.wav,
        bitRate: 128000,
        sampleRate: 16000,
      );

      if (kIsWeb) {
        // Web requires path parameter (use empty string per record package example).
        await _recorder.start(config, path: '');
        _isRecording = true;
        _recordingPath = 'web_recording.wav';
        return _recordingPath;
      }

      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'recording_${DateTime.now().millisecondsSinceEpoch}.wav';
      _recordingPath = '${dir.path}/audio_recordings/$fileName';

      await _recorder.start(config, path: _recordingPath!);
      _isRecording = true;
      return _recordingPath;
    } catch (e) {
      debugPrint('Error starting recording: $e');
      return null;
    }
  }

  Future<String?> stopRecording() async {
    try {
      final path = await _recorder.stop();
      _isRecording = false;
      _recordingPath = path ?? _recordingPath;
      return _recordingPath;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      return null;
    }
  }

  Future<void> cancelRecording() async {
    try {
      await _recorder.cancel();
      if (_recordingPath != null && !kIsWeb) {
        await deleteAudioFile(_recordingPath!);
      }
      _isRecording = false;
      _recordingPath = null;
    } catch (e) {
      debugPrint('Error canceling recording: $e');
    }
  }

  Future<Duration?> getRecordingDuration(String filePath) async {
    return estimateWavDuration(filePath);
  }

  Future<void> deleteRecording(String filePath) async {
    await deleteAudioFile(filePath);
  }

  void dispose() {
    _recorder.dispose();
  }
}
