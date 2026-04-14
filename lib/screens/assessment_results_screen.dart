import 'package:flutter/material.dart';

class AssessmentResultsScreen extends StatelessWidget {
  const AssessmentResultsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Mock risk score data
    final riskScore = 0.45;
    final confidence = 0.87;
    final riskLevel = 'Modéré';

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
              // Risk Score Summary
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.shade400,
                      Colors.blue.shade600,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Évaluation du risque',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            value: riskScore,
                            strokeWidth: 8,
                            backgroundColor: Colors.white.withOpacity(0.3),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getRiskColor(riskScore),
                            ),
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
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Confidence: ${(confidence * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Risk Description
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getRiskColor(riskScore).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getRiskColor(riskScore),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Résumé du test',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getRiskDescription(riskScore),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Biomarkers detected
              const Text(
                'Indicateurs vocaux',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildBiomarkerItem(
                'Speech Rate Variation',
                'Moderate variations detected',
                Colors.orange,
              ),
              _buildBiomarkerItem(
                'Pause Duration',
                'Longer than normal pauses detected',
                Colors.orange,
              ),
              _buildBiomarkerItem(
                'Speech Clarity',
                'Clear speech patterns',
                Colors.green,
              ),
              _buildBiomarkerItem(
                'Word Frequency',
                'Normal word usage patterns',
                Colors.green,
              ),
              const SizedBox(height: 24),

              // Detailed Analysis
              const Text(
                'Analyse détaillée',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildAnalysisCard(
                'Transcription',
                'The passage describes a typical morning routine. Alice wakes up at 7 AM and checks the weather. She prepares breakfast and takes care of her daily activities...',
              ),
              const SizedBox(height: 12),
              _buildAnalysisCard(
                'Language Analysis',
                '• Vocabulary complexity: Normal\n• Sentence structure: Coherent\n• Memory reference scores: Good\n• Semantic clarity: Normal',
              ),
              const SizedBox(height: 24),

              // Recommendations
              const Text(
                'Recommandations',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildRecommendation(
                '👨‍⚕️ Consult with a healthcare professional for evaluation',
              ),
              _buildRecommendation(
                '📋 Schedule cognitive assessments if recommended by doctor',
              ),
              _buildRecommendation(
                '📅 Regular monitoring recommended (every 6 months)',
              ),
              _buildRecommendation(
                '🧠 Consider cognitive training exercises',
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/home');
                      },
                      icon: const Icon(Icons.home),
                      label: const Text('Accueil'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Résultats enregistrés avec succès !'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Enregistrer'),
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

  Widget _buildBiomarkerItem(String title, String description, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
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
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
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
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRiskColor(double score) {
    if (score < 0.3) return Colors.green;
    if (score < 0.7) return Colors.orange;
    return Colors.red;
  }

  String _getRiskDescription(double score) {
    if (score < 0.3) {
      return 'Low risk - Normal cognitive patterns detected. Your assessment shows typical speech characteristics with no significant cognitive decline indicators.';
    } else if (score < 0.7) {
      return 'Moderate risk - Some cognitive decline indicators present. While not diagnostic, these patterns warrant professional evaluation and regular monitoring.';
    } else {
      return 'High risk - Significant cognitive decline indicators detected. Please consult with a healthcare professional for proper evaluation and diagnosis.';
    }
  }
}
