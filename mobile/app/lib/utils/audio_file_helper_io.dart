import 'dart:io';

Future<bool> audioFileExists(String path) async {
  return File(path).exists();
}

Future<void> deleteAudioFile(String path) async {
  final file = File(path);
  if (await file.exists()) {
    await file.delete();
  }
}

Future<Duration?> estimateWavDuration(String path) async {
  try {
    final file = File(path);
    if (!await file.exists()) {
      return null;
    }
    final fileSize = await file.length();
    const byteRate = 16000 * 2; // 16 kHz, 16-bit mono
    return Duration(seconds: fileSize ~/ byteRate);
  } catch (_) {
    return null;
  }
}
