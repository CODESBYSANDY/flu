import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/timetable_model.dart';
import '../../data/models/user_model.dart';

abstract class TimetableRepository {
  Future<List<TimetableEntry>> getDailyTimetable(int dayOfWeek);
  Future<TimetableEntry?> getCurrentClass();
  Future<TimetableEntry?> getNextClass();
}

class MockTimetableRepository implements TimetableRepository {
  // Mock data for a typical week (assuming standard college hours)
  List<TimetableEntry> _generateMockData() {
    final today = DateTime.now().weekday;
    return [
      TimetableEntry(
        id: '1',
        subjectName: 'Data Structures',
        room: 'Lab 301',
        teacherName: 'Prof. Smith',
        startTime: const TimeOfDay(hour: 09, minute: 00),
        endTime: const TimeOfDay(hour: 10, minute: 30),
        dayOfWeek: today,
      ),
      TimetableEntry(
        id: '2',
        subjectName: 'Algorithms',
        room: 'Hall A',
        teacherName: 'Dr. Johnson',
        startTime: const TimeOfDay(hour: 10, minute: 45),
        endTime: const TimeOfDay(hour: 12, minute: 15),
        dayOfWeek: today,
      ),
      TimetableEntry(
        id: '3',
        subjectName: 'Database Systems',
        room: 'Lab 202',
        teacherName: 'Mrs. Davis',
        startTime: const TimeOfDay(hour: 13, minute: 15),
        endTime: const TimeOfDay(hour: 14, minute: 45),
        dayOfWeek: today,
      ),
      TimetableEntry(
        id: '4',
        subjectName: 'Computer Networks',
        room: 'Hall B',
        teacherName: 'Mr. Wilson',
        startTime: const TimeOfDay(hour: 15, minute: 00),
        endTime: const TimeOfDay(hour: 16, minute: 30),
        dayOfWeek: today,
      ),
    ];
  }

  @override
  Future<List<TimetableEntry>> getDailyTimetable(int dayOfWeek) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _generateMockData().where((e) => e.dayOfWeek == dayOfWeek).toList();
  }

  @override
  Future<TimetableEntry?> getCurrentClass() async {
    // Return a mock current class if within hours, even if exact time doesn't match for demo
    // OR return actual logic. Let's try actua logic but fallback to first item for demo if empty?
    // No, better to simulate accurately or force one for demo.
    // Let's use the helper logic.
    await Future.delayed(const Duration(milliseconds: 200));
    final now = DateTime.now();
    final todaySchedule = _generateMockData();
    
    try {
      return todaySchedule.firstWhere((e) => e.isCurrent(now));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<TimetableEntry?> getNextClass() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final now = DateTime.now();
    final todaySchedule = _generateMockData();
    
    final upcoming = todaySchedule.where((e) => e.isUpcomingToday(now)).toList();
    if (upcoming.isNotEmpty) {
      upcoming.sort((a, b) {
        final aMin = a.startTime.hour * 60 + a.startTime.minute;
        final bMin = b.startTime.hour * 60 + b.startTime.minute;
        return aMin.compareTo(bMin);
      });
      return upcoming.first;
    }
    return null;
  }
}

final timetableRepositoryProvider = Provider<TimetableRepository>((ref) {
  return MockTimetableRepository();
});
