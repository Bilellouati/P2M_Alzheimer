import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../utils/audio_file_helper.dart';

import '../models/patient.dart';
import '../services/api_service.dart';
import '../services/app_preferences.dart';
import '../services/audio_service.dart';
import '../services/database_service.dart';
import 'assessment_results_screen.dart';

class AudioRecordingScreen extends StatefulWidget {
  final Patient patient;

  const AudioRecordingScreen({Key? key, required this.patient}) : super(key: key);

  @override
  State<AudioRecordingScreen> createState() => _AudioRecordingScreenState();
}

class _AudioRecordingScreenState extends State<AudioRecordingScreen> {
  final AudioService _audioService = AudioService();
  final ApiService _apiService = ApiService();
  final AppPreferences _prefs = AppPreferences();
  final DatabaseService _db = DatabaseService();

  bool _isRecording = false;
  bool _isAnalyzing = false;
  String? _audioPath;
  Uint8List? _audioBytes;
  String? _audioFilename;
  Duration _recordingDuration = Duration.zero;
  Timer? _timer;
  Timer? _analyzeTimer;
  Duration _analyzeElapsed = Duration.zero;
  String? _statusMessage;

  @override
  void dispose() {
    _timer?.cancel();
    _analyzeTimer?.cancel();
    _audioService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrement', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, 10))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Image à décrire', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 14),
                  Text(
                    'Regardez l’image ci-dessous et décrivez ce que vous voyez à voix haute.',
                    style: TextStyle(color: Colors.black54, height: 1.5),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0FF),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF2F5BFF), width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.asset(
                  'assets/images/coockie_theft.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.image_not_supported, size: 62, color: Color(0xFF2F5BFF)),
                          SizedBox(height: 16),
                          Text('Image non chargée', style: TextStyle(fontSize: 14, color: Colors.black54)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F7FF),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildStep('1', 'Enregistrez ou importez un fichier audio'),
                  _buildStep('2', 'Décrivez l’image à voix haute (≥ 5 secondes)'),
                  _buildStep('3', 'Lancez l’analyse (peut prendre quelques minutes)'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 18, offset: Offset(0, 10))],
              ),
              child: Column(
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isRecording ? const Color(0xFFEB5757) : const Color(0xFF2F5BFF),
                    ),
                    child: Icon(
                      _isRecording ? Icons.stop : Icons.mic,
                      color: Colors.white,
                      size: 60,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _formatDuration(_recordingDuration),
                    style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
                  ),
                  if (_audioPath != null) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        _audioPath!.split(RegExp(r'[/\\]')).last,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (kIsWeb) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFFFB300)),
                ),
                child: const Text(
                  'Sur le navigateur, utilisez « Importer un fichier audio » pour l’analyse.',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (_isAnalyzing || kIsWeb) ? null : _toggleRecording,
                    icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                    label: Text(_isRecording ? 'Arrêter' : 'Démarrer'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _isAnalyzing || _isRecording ? null : _resetRecording,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réinitialiser'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Color(0xFF2F5BFF)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isAnalyzing || _isRecording ? null : _pickAudioFile,
              icon: const Icon(Icons.upload_file),
              label: const Text('Importer un fichier audio'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Color(0xFF2F5BFF)),
              ),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _statusMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _statusMessage!.startsWith('Erreur') ? Colors.red : Colors.black54,
                  fontSize: 13,
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canAnalyze ? _runAnalysis : null,
                child: _isAnalyzing
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Analyse… ${_formatDuration(_analyzeElapsed)}',
                          ),
                        ],
                      )
                    : const Text('Analyser l’enregistrement'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _canAnalyze {
    if (_isRecording || _isAnalyzing) return false;
    if (kIsWeb) return _audioBytes != null && _audioBytes!.isNotEmpty;
    return _audioPath != null;
  }

  Future<bool> _hasValidAudio() async {
    if (kIsWeb) return _audioBytes != null && _audioBytes!.isNotEmpty;
    if (_audioPath == null) return false;
    return audioFileExists(_audioPath!);
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF2F5BFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87))),
        ],
      ),
    );
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await _audioService.stopRecording();
      _timer?.cancel();
      setState(() {
        _isRecording = false;
        _audioPath = path;
        _audioBytes = null;
        _audioFilename = path?.split(RegExp(r'[/\\]')).last;
        if (path != null) {
          _statusMessage = 'Enregistrement terminé.';
        }
      });
    } else {
      final path = await _audioService.startRecording();
      if (path == null) {
        setState(() => _statusMessage = 'Erreur: permission micro refusée.');
        return;
      }
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() => _recordingDuration = Duration(seconds: _recordingDuration.inSeconds + 1));
        }
      });
      setState(() {
        _isRecording = true;
        _audioPath = path;
        _audioBytes = null;
        _audioFilename = path?.split(RegExp(r'[/\\]')).last;
        _recordingDuration = Duration.zero;
        _statusMessage = 'Enregistrement en cours…';
      });
    }
  }

  void _resetRecording() {
    _timer?.cancel();
    if (_audioPath != null) {
      _audioService.deleteRecording(_audioPath!);
    }
    setState(() {
      _isRecording = false;
      _audioPath = null;
      _audioBytes = null;
      _audioFilename = null;
      _recordingDuration = Duration.zero;
      _statusMessage = null;
    });
  }

  Future<void> _pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['wav', 'mp3', 'm4a', 'ogg', 'flac'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    final name = file.name;

    if (kIsWeb) {
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) return;
      setState(() {
        _audioBytes = bytes;
        _audioFilename = name;
        _audioPath = name;
        _recordingDuration = Duration.zero;
        _statusMessage = 'Fichier importé: $name';
      });
      return;
    }

    if (file.path == null) return;
    final path = file.path!;
    final duration = await _audioService.getRecordingDuration(path);
    setState(() {
      _audioPath = path;
      _audioBytes = null;
      _audioFilename = name;
      _recordingDuration = duration ?? Duration.zero;
      _statusMessage = 'Fichier importé: $name';
    });
  }

  Future<void> _runAnalysis() async {
    if (!await _hasValidAudio()) return;

    final preset = await _prefs.getPreset();
    _analyzeTimer?.cancel();
    _analyzeElapsed = Duration.zero;
    _analyzeTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _analyzeElapsed += const Duration(seconds: 1));
      }
    });

    setState(() {
      _isAnalyzing = true;
      _statusMessage =
          'Analyse en cours (Whisper + modèle, préréglage: $preset). '
          'Peut prendre plusieurs minutes…';
    });

    try {
      final healthy = await _apiService.healthCheck();
      if (!healthy) {
        throw Exception(
          'Serveur inaccessible. Lancez: python scripts/run_api.py',
        );
      }

      final assessment = await _apiService.analyzeAudio(
        widget.patient.id,
        _audioPath ?? _audioFilename ?? 'audio.wav',
        preset: preset,
        audioBytes: kIsWeb ? _audioBytes : null,
        audioFilename: _audioFilename ?? 'audio.wav',
      );

      if (!kIsWeb) {
        try {
          await _db.insertPatient(widget.patient);
          await _db.insertAssessment(assessment);
        } catch (e) {
          debugPrint('Local save skipped: $e');
        }
      }

      if (!mounted) return;
      final proc = assessment.analysisDetails['processingTimeSec'];
      setState(() {
        _statusMessage = proc != null
            ? 'Analyse terminée en ${proc}s. Résultats enregistrés.'
            : 'Analyse terminée. Résultats enregistrés.';
      });

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AssessmentResultsScreen(
            assessment: assessment,
            patient: widget.patient,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur: $e';
      });
    } finally {
      _analyzeTimer?.cancel();
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
