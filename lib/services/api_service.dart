import 'package:dio/dio.dart';
import '../models/assessment.dart';
import '../models/patient.dart';

class ApiService {
  late Dio _dio;
  final String baseUrl;

  ApiService({this.baseUrl = 'http://localhost:8000/api'}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        contentType: 'application/json',
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add authorization headers if needed
          return handler.next(options);
        },
        onError: (error, handler) {
          print('API Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  // Patient endpoints
  Future<List<Patient>> getAllPatients() async {
    try {
      final response = await _dio.get('/patients');
      return (response.data as List)
          .map((p) => Patient.fromJson(p as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Patient> getPatient(String id) async {
    try {
      final response = await _dio.get('/patients/$id');
      return Patient.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  Future<Patient> createPatient(Patient patient) async {
    try {
      final response = await _dio.post(
        '/patients',
        data: patient.toJson(),
      );
      return Patient.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  Future<Patient> updatePatient(String id, Patient patient) async {
    try {
      final response = await _dio.put(
        '/patients/$id',
        data: patient.toJson(),
      );
      return Patient.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePatient(String id) async {
    try {
      await _dio.delete('/patients/$id');
    } catch (e) {
      rethrow;
    }
  }

  // Assessment endpoints
  Future<List<Assessment>> getPatientAssessments(String patientId) async {
    try {
      final response = await _dio.get('/assessments', queryParameters: {
        'patientId': patientId,
      });
      return (response.data as List)
          .map((a) => Assessment.fromJson(a as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Assessment> getAssessment(String id) async {
    try {
      final response = await _dio.get('/assessments/$id');
      return Assessment.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  Future<Assessment> analyzeAudio(
    String patientId,
    String audioFilePath,
  ) async {
    try {
      final formData = FormData.fromMap({
        'patientId': patientId,
        'audio': await MultipartFile.fromFile(audioFilePath),
      });

      final response = await _dio.post(
        '/assessments/analyze',
        data: formData,
      );
      return Assessment.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  Future<Assessment> saveAssessment(Assessment assessment) async {
    try {
      final response = await _dio.post(
        '/assessments',
        data: assessment.toJson(),
      );
      return Assessment.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteAssessment(String id) async {
    try {
      await _dio.delete('/assessments/$id');
    } catch (e) {
      rethrow;
    }
  }

  // Health check
  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
