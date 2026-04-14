import 'package:flutter/material.dart';

class PatientHistoryScreen extends StatelessWidget {
  const PatientHistoryScreen({Key? key}) : super(key: key);

  final assessments = const [
    {'date': '05 Avr 2024', 'riskScore': 0.45, 'risk': 'Modéré', 'duration': '2:45'},
    {'date': '08 Mar 2024', 'riskScore': 0.38, 'risk': 'Normal', 'duration': '2:30'},
    {'date': '10 Fév 2024', 'riskScore': 0.42, 'risk': 'Modéré', 'duration': '2:55'},
    {'date': '15 Jan 2024', 'riskScore': 0.35, 'risk': 'Normal', 'duration': '2:20'},
  ];

  Color riskColor(double score) {
    return score < 0.3 ? Colors.green : score < 0.7 ? Colors.orange : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Historique des tests', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _buildSummaryCard('5', 'Tests effectués', Colors.blue)),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard('Normal', 'Dernier résultat', Colors.green)),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard('2 Avr', 'Dernier test', Colors.black87)),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Tendance du risque', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 22, offset: Offset(0, 12))],
              ),
              child: SizedBox(
                height: 180,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(4, (index) {
                    final score = [0.45, 0.38, 0.42, 0.35][index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 22,
                          height: score * 180,
                          decoration: BoxDecoration(
                            color: riskColor(score),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text('M${index + 1}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      ],
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Tests précédents', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...List.generate(4, (index) {
              final assessment = assessments[index];
              final score = assessment['riskScore'] as double;
              return Column(
                children: [
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: riskColor(score).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            '${(score * 100).toInt()}%',
                            style: TextStyle(fontWeight: FontWeight.bold, color: riskColor(score)),
                          ),
                        ),
                      ),
                      title: Text(assessment['date'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(assessment['duration'] as String),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                      onTap: () => Navigator.pushNamed(context, '/assessment-results'),
                    ),
                  ),
                  if (index < 3) const SizedBox(height: 12),
                ],
              );
            }),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/audio-recording'),
                icon: const Icon(Icons.mic),
                label: const Text('Nouveau test'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 18, offset: Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}
