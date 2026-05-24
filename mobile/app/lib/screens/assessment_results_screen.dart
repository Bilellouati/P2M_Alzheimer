import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/assessment.dart';
import '../models/patient.dart';
import '../services/database_service.dart';

class AssessmentResultsScreen extends StatefulWidget {
  final Assessment assessment;
  final Patient patient;

  const AssessmentResultsScreen({
    Key? key,
    required this.assessment,
    required this.patient,
  }) : super(key: key);

  @override
  State<AssessmentResultsScreen> createState() => _AssessmentResultsScreenState();
}

class _AssessmentResultsScreenState extends State<AssessmentResultsScreen> {
  final DatabaseService _db = DatabaseService();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _saveLocally(silent: true);
  }

  double get riskScore => widget.assessment.riskScore.score;
  double get confidence => widget.assessment.riskScore.confidence;
  String get riskLevel => widget.assessment.riskScore.riskLevel;

  String get predictedClass =>
      widget.assessment.analysisDetails['predictedClass']?.toString() ?? '—';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Résultats du test', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.blue.shade400, Colors.blue.shade600],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Évaluation du risque',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Classe: $predictedClass',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            value: riskScore.clamp(0.0, 1.0),
                            strokeWidth: 8,
                            backgroundColor: Colors.white.withOpacity(0.3),
                            valueColor: AlwaysStoppedAnimation<Color>(_getRiskColor(riskScore)),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              '${(riskScore * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              riskLevel,
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Confiance: ${(confidence * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getRiskColor(riskScore).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getRiskColor(riskScore)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Résumé du test',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getRiskDescription(riskScore),
                      style: const TextStyle(fontSize: 14, height: 1.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Indicateurs vocaux',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...widget.assessment.riskScore.biomarkers.map(
                (b) => _buildBiomarkerItem(b, _getRiskColor(riskScore)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Analyse détaillée',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildAnalysisCard(
                'Transcription',
                widget.assessment.transcription.isEmpty
                    ? 'Aucune transcription disponible.'
                    : widget.assessment.transcription,
              ),
              const SizedBox(height: 12),
              _buildAnalysisCard(
                'Probabilités du modèle',
                'AD: ${(_prob('prob_AD') * 100).toStringAsFixed(1)}%\n'
                    'Control: ${(_prob('prob_Control') * 100).toStringAsFixed(1)}%\n'
                    'MCI: ${(_prob('prob_MCI') * 100).toStringAsFixed(1)}%\n'
                    'Preset: ${widget.assessment.analysisDetails['preset'] ?? 'balanced'}',
              ),
              const SizedBox(height: 24),
              const Text(
                'Recommandations',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildRecommendation(
                'Consultez un professionnel de santé pour une évaluation complète.',
              ),
              _buildRecommendation(
                'Ce résultat est indicatif et ne remplace pas un diagnostic médical.',
              ),
              if (predictedClass == 'MCI' || predictedClass == 'AD')
                _buildRecommendation(
                  'Un suivi cognitif régulier peut être recommandé.',
                ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                      icon: const Icon(Icons.home),
                      label: const Text('Accueil'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveLocally,
                      icon: Icon(_saved ? Icons.check : Icons.save),
                      label: Text(_saved ? 'Enregistré' : 'Enregistrer'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _prob(String key) {
    final v = widget.assessment.analysisDetails[key];
    if (v is num) return v.toDouble();
    return 0;
  }

  Future<void> _saveLocally({bool silent = false}) async {
    if (kIsWeb) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sur le navigateur, l’historique local n’est pas disponible.'),
          ),
        );
      }
      return;
    }
    try {
      await _db.insertPatient(widget.patient);
      await _db.insertAssessment(widget.assessment);
      if (mounted) setState(() => _saved = true);
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Résultats enregistrés localement.')),
        );
      }
    } catch (e) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur enregistrement: $e')),
        );
      }
    }
  }

  Widget _buildBiomarkerItem(String description, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(description, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisCard(String title, String content) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          Text(content, style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildRecommendation(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Color _getRiskColor(double score) {
    if (score < 0.35) return Colors.green;
    if (score < 0.65) return Colors.orange;
    return Colors.red;
  }

  String _getRiskDescription(double score) {
    if (score < 0.35) {
      return 'Risque faible — profil vocal proche des patterns de contrôle. '
          'Aucun indicateur majeur de déclin cognitif détecté par le modèle.';
    } else if (score < 0.65) {
      return 'Risque modéré — certains indicateurs vocaux suggèrent un suivi. '
          'Une évaluation clinique est recommandée.';
    } else {
      return 'Risque élevé — le modèle détecte des patterns associés à un déclin cognitif. '
          'Consultez un professionnel de santé.';
    }
  }
}
