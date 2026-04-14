import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class AudioService {
  late AudioRecorder _recorder;
  String? _recordingPath;
  bool _isRecording = false;

  AudioService() {
    _recorder = AudioRecorder();
  }

  bool get isRecording => _isRecording;
  String? get recordingPath => _recordingPath;

  Future<bool> requestPermissions() async {
    final hasPermission = await _recorder.hasPermission();
    return hasPermission;
  }

  Future<String?> startRecording() async {
    try {
      if (!await requestPermissions()) {
        return null;
      }

      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'recording_${DateTime.now().millisecondsSinceEpoch}.wav';
      _recordingPath = '${dir.path}/audio_recordings/$fileName';

      // Create directory if it doesn't exist
      final recordingDir = Directory('${dir.path}/audio_recordings');
      if (!recordingDir.existsSync()) {
        recordingDir.createSync(recursive: true);
      }

      await _recorder.start(
        RecordConfig(
          encoder: AudioEncoder.wav,
          bitRate: 128000,
          sampleRate: 16000,
        ),
        path: _recordingPath!,
      );

      _isRecording = true;
      return _recordingPath;
    } catch (e) {
      print('Error starting recording: $e');
      return null;
    }
  }

  Future<String?> stopRecording() async {
    try {
      final path = await _recorder.stop();
      _isRecording = false;
      return path;
    } catch (e) {
      print('Error stopping recording: $e');
      return null;
    }
  }

  Future<void> cancelRecording() async {
    try {
      await _recorder.cancel();
      if (_recordingPath != null) {
        final file = File(_recordingPath!);
        if (file.existsSync()) {
          await file.delete();
        }
      }
      _isRecording = false;
      _recordingPath = null;
    } catch (e) {
      print('Error canceling recording: $e');
    }
  }

  Future<Duration?> getRecordingDuration(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        return null;
      }

      // For WAV files, we can estimate duration from file size
      // This is a simplified approach - in production, use a proper audio library
      final fileSize = file.lengthSync();
      final byteRate = 16000 * 2 * 1; // 16kHz, 16-bit, mono
      final durationSeconds = fileSize ~/ byteRate;

      return Duration(seconds: durationSeconds);
    } catch (e) {
      print('Error getting duration: $e');
      return null;
    }
  }

  Future<void> deleteRecording(String filePath) async {
    try {
      final file = File(filePath);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting recording: $e');
    }
  }

  void dispose() {
    _recorder.dispose();
  }
}
