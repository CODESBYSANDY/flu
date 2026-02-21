import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../models/attendance_model.dart';

// Simple Session State
class AttendanceSession {
  final String sessionId;
  final String subjectCode;
  final DateTime startTime;

  AttendanceSession({
    required this.sessionId,
    required this.subjectCode,
    required this.startTime,
  });
}

abstract class AttendanceRepository {
  Future<List<AttendanceModel>> getHistory();
  Future<void> markAttendance(String sessionId, bool isPresent);
  void startSession(String subjectCode);
  void stopSession();
  Stream<AttendanceSession?> get activeSession;
  AttendanceSession? get currentSessionValue;
}

class MockAttendanceRepository implements AttendanceRepository {
  final List<AttendanceModel> _history = [
    AttendanceModel(id: '1', subject: 'Data Structures', date: DateTime.now().subtract(const Duration(days: 1)), isPresent: true, status: 'Present'),
    AttendanceModel(id: '2', subject: 'Algorithms', date: DateTime.now().subtract(const Duration(days: 2)), isPresent: false, status: 'Absent'),
    AttendanceModel(id: '3', subject: 'DBMS', date: DateTime.now().subtract(const Duration(days: 3)), isPresent: true, status: 'Present'),
  ];

  // Global Session State
  final _sessionController = StreamController<AttendanceSession?>.broadcast();
  AttendanceSession? _currentSession;

  MockAttendanceRepository() {
     _sessionController.add(null); // Initial state
  }

  @override
  Future<List<AttendanceModel>> getHistory() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _history;
  }

  @override
  Stream<AttendanceSession?> get activeSession => _sessionController.stream;

  @override
  AttendanceSession? get currentSessionValue => _currentSession;

  @override
  void startSession(String subjectCode) {
    final session = AttendanceSession(
      sessionId: DateTime.now().millisecondsSinceEpoch.toString(),
      subjectCode: subjectCode,
      startTime: DateTime.now(),
    );
    _currentSession = session;
    _sessionController.add(session);
  }

  @override
  void stopSession() {
    _currentSession = null;
    _sessionController.add(null);
  }

  @override
  Future<void> markAttendance(String sessionId, bool isPresent) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Find subject name from current session if matches, else unknown
    String subjectName = 'Unknown';
    if (_currentSession?.sessionId == sessionId) {
      subjectName = _currentSession!.subjectCode;
    }

    if (isPresent) {
      _history.insert(0, AttendanceModel.present(
        subject: subjectName,
        sessionId: sessionId,
      ));
    } else {
      _history.insert(0, AttendanceModel.absent(
        subject: subjectName,
        sessionId: sessionId,
      ));
    }
  }
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return MockAttendanceRepository();
});
