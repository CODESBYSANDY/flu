import 'package:flutter/material.dart';

class TimetableEntry {
  final String id;
  final String subjectName;
  final String room;
  final String teacherName;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int dayOfWeek; // 1 = Monday, 7 = Sunday

  TimetableEntry({
    required this.id,
    required this.subjectName,
    required this.room,
    required this.teacherName,
    required this.startTime,
    required this.endTime,
    required this.dayOfWeek,
  });

  // Helper to check if this entry is happening right now
  bool isCurrent(DateTime now) {
    if (now.weekday != dayOfWeek) return false;
    
    final startMinutes = startTime.hour * 60 + startTime.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;
    final nowMinutes = now.hour * 60 + now.minute;

    return nowMinutes >= startMinutes && nowMinutes < endMinutes;
  }
  
  // Helper to check if this entry is in the future today
  bool isUpcomingToday(DateTime now) {
    if (now.weekday != dayOfWeek) return false;
    final startMinutes = startTime.hour * 60 + startTime.minute;
    final nowMinutes = now.hour * 60 + now.minute;
    return nowMinutes < startMinutes;
  }
}
