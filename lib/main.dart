import 'package:flutter/material.dart';

import 'models/patient.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/patient_profile_screen.dart';
import 'screens/audio_recording_screen.dart';
import 'screens/assessment_results_screen.dart';
import 'screens/patient_history_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const AlzheimerDetectionApp());
}

class AlzheimerDetectionApp extends StatefulWidget {
  const AlzheimerDetectionApp({Key? key}) : super(key: key);

  @override
  State<AlzheimerDetectionApp> createState() => _AlzheimerDetectionAppState();
}

class _AlzheimerDetectionAppState extends State<AlzheimerDetectionApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  Patient? _currentPatient;

  void _handleLogin(Patient patient) {
    setState(() {
      _currentPatient = patient;
    });
    _navigatorKey.currentState?.pushReplacement(
      MaterialPageRoute(
        builder: (context) => HomeScreen(patient: patient),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'AlzheimerAI Detector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2F5BFF),
        scaffoldBackgroundColor: const Color(0xFFF5F8FF),
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2F5BFF),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          color: Colors.white,
          foregroundColor: Colors.black87,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2F5BFF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          contentPadding: const EdgeInsets.all(18),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: LoginScreen(onLogin: _handleLogin),
      routes: {
        '/home': (context) => HomeScreen(patient: _currentPatient!),
        '/patient-profile': (context) => const PatientProfileScreen(),
        '/audio-recording': (context) => const AudioRecordingScreen(),
        '/assessment-results': (context) => const AssessmentResultsScreen(),
        '/patient-history': (context) => PatientHistoryScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
