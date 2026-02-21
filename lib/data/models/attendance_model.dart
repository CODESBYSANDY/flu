class AttendanceModel {
  final String id;
  final String subject;
  final DateTime date;
  final bool isPresent;
  final String status; // 'Present', 'Absent', 'On-Duty'
  final String? sessionId; // New: Link to a specific session

  AttendanceModel({
    required this.id,
    required this.subject,
    required this.date,
    required this.isPresent,
    required this.status,
    this.sessionId,
  });

  // Factory for creating a new record
  factory AttendanceModel.present({
    required String subject,
    required String sessionId,
  }) {
    return AttendanceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subject: subject,
      date: DateTime.now(),
      isPresent: true,
      status: 'Present',
      sessionId: sessionId,
    );
  }

  factory AttendanceModel.absent({
    required String subject,
    required String sessionId,
  }) {
   return AttendanceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subject: subject,
      date: DateTime.now(),
      isPresent: false,
      status: 'Absent',
      sessionId: sessionId,
    );
  }
}
