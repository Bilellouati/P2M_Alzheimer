import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/patient.dart';
import '../models/assessment.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'alzheimer_detection.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Patients table
    await db.execute('''
      CREATE TABLE patients(
        id TEXT PRIMARY KEY,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        dateOfBirth TEXT NOT NULL,
        gender TEXT NOT NULL,
        email TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        medicalHistory TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Assessments table
    await db.execute('''
      CREATE TABLE assessments(
        id TEXT PRIMARY KEY,
        patientId TEXT NOT NULL,
        audioFilePath TEXT NOT NULL,
        recordedAt TEXT NOT NULL,
        duration INTEGER NOT NULL,
        transcription TEXT,
        riskScore REAL NOT NULL,
        riskLevel TEXT NOT NULL,
        confidence REAL NOT NULL,
        biomarkers TEXT,
        analysisDetails TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (patientId) REFERENCES patients(id)
      )
    ''');

    // Create index for faster queries
    await db.execute('''
      CREATE INDEX idx_assessments_patientId ON assessments(patientId)
    ''');
    await db.execute('''
      CREATE INDEX idx_assessments_recordedAt ON assessments(recordedAt)
    ''');
  }

  // Patient operations
  Future<void> insertPatient(Patient patient) async {
    final db = await database;
    await db.insert(
      'patients',
      _patientToMap(patient),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Patient>> getAllPatients() async {
    final db = await database;
    final maps = await db.query('patients');
    return maps.map((m) => _mapToPatient(m)).toList();
  }

  Future<Patient?> getPatient(String id) async {
    final db = await database;
    final maps = await db.query(
      'patients',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return _mapToPatient(maps.first);
  }

  Future<void> updatePatient(Patient patient) async {
    final db = await database;
    await db.update(
      'patients',
      _patientToMap(patient),
      where: 'id = ?',
      whereArgs: [patient.id],
    );
  }

  Future<void> deletePatient(String id) async {
    final db = await database;
    await db.delete(
      'patients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Assessment operations
  Future<void> insertAssessment(Assessment assessment) async {
    final db = await database;
    await db.insert(
      'assessments',
      _assessmentToMap(assessment),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Assessment>> getPatientAssessments(String patientId) async {
    final db = await database;
    final maps = await db.query(
      'assessments',
      where: 'patientId = ?',
      whereArgs: [patientId],
      orderBy: 'recordedAt DESC',
    );
    return maps.map((m) => _mapToAssessment(m)).toList();
  }

  Future<Assessment?> getAssessment(String id) async {
    final db = await database;
    final maps = await db.query(
      'assessments',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return _mapToAssessment(maps.first);
  }

  Future<void> updateAssessment(Assessment assessment) async {
    final db = await database;
    await db.update(
      'assessments',
      _assessmentToMap(assessment),
      where: 'id = ?',
      whereArgs: [assessment.id],
    );
  }

  Future<void> deleteAssessment(String id) async {
    final db = await database;
    await db.delete(
      'assessments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Helper methods
  Map<String, dynamic> _patientToMap(Patient patient) => {
        'id': patient.id,
        'firstName': patient.firstName,
        'lastName': patient.lastName,
        'dateOfBirth': patient.dateOfBirth.toIso8601String(),
        'gender': patient.gender,
        'email': patient.email,
        'phoneNumber': patient.phoneNumber,
        'medicalHistory': patient.medicalHistory,
        'createdAt': patient.createdAt.toIso8601String(),
        'updatedAt': patient.updatedAt.toIso8601String(),
      };

  Patient _mapToPatient(Map<String, dynamic> map) => Patient(
        id: map['id'] as String,
        firstName: map['firstName'] as String,
        lastName: map['lastName'] as String,
        dateOfBirth: DateTime.parse(map['dateOfBirth'] as String),
        gender: map['gender'] as String,
        email: map['email'] as String,
        phoneNumber: map['phoneNumber'] as String,
        medicalHistory: map['medicalHistory'] as String? ?? '',
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );

  Map<String, dynamic> _assessmentToMap(Assessment assessment) => {
        'id': assessment.id,
        'patientId': assessment.patientId,
        'audioFilePath': assessment.audioFilePath,
        'recordedAt': assessment.recordedAt.toIso8601String(),
        'duration': assessment.duration.inSeconds,
        'transcription': assessment.transcription,
        'riskScore': assessment.riskScore.score,
        'riskLevel': assessment.riskScore.riskLevel,
        'confidence': assessment.riskScore.confidence,
        'biomarkers': assessment.riskScore.biomarkers.join(','),
        'analysisDetails': assessment.analysisDetails.toString(),
        'notes': assessment.notes,
        'createdAt': assessment.createdAt.toIso8601String(),
      };

  Assessment _mapToAssessment(Map<String, dynamic> map) {
    final biomarkersStr = map['biomarkers'] as String?;
    final biomarkers = biomarkersStr?.isNotEmpty == true
        ? biomarkersStr!.split(',')
        : <String>[];

    return Assessment(
      id: map['id'] as String,
      patientId: map['patientId'] as String,
      audioFilePath: map['audioFilePath'] as String,
      recordedAt: DateTime.parse(map['recordedAt'] as String),
      duration: Duration(seconds: map['duration'] as int),
      transcription: map['transcription'] as String? ?? '',
      riskScore: AlzheimersRiskScore(
        score: map['riskScore'] as double,
        riskLevel: map['riskLevel'] as String,
        confidence: map['confidence'] as double,
        biomarkers: biomarkers,
      ),
      analysisDetails: map['analysisDetails'] as Map<String, dynamic>? ?? {},
      notes: map['notes'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
