import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/attendance_repository.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AttendanceControlScreen extends ConsumerStatefulWidget {
  const AttendanceControlScreen({super.key});

  @override
  ConsumerState<AttendanceControlScreen> createState() => _AttendanceControlScreenState();
}

class _AttendanceControlScreenState extends ConsumerState<AttendanceControlScreen> {
  Timer? _uiTimer;
  
  @override
  void initState() {
    super.initState();
    // Start a UI timer to update elapsed time every second if a session is active
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        // We just need to trigger a rebuild to update the elapsed time display
        // The actual session state is handled by Riverpod
        final session = ref.read(attendanceRepositoryProvider).currentSessionValue; 
        if (session != null) {
           setState(() {}); 
        }
      }
    });
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    super.dispose();
  }

  String _getElapsedTime(DateTime startTime) {
    final duration = DateTime.now().difference(startTime);
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(attendanceRepositoryProvider);
    // Use a StreamProvider or just watch the stream in a way that triggers rebuilds.
    // Since we are in a ConsumerStatefulWidget, let's use a StreamBuilder but carefully, 
    // OR better, let's wrap the stream in a provider to watch it safely.
    // For this fix, I'll use the repository's activeSession stream directly with a StreamBuilder 
    // BUT I will NOT set state inside the builder. The UI timer above handles the "tick".
    
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Control')),
      body: StreamBuilder<AttendanceSession?>(
        stream: repository.activeSession,
        builder: (context, snapshot) {
          final session = snapshot.data;
          final isSessionActive = session != null;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isSessionActive) ...[
                    // Active Animation
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.wifi_tethering, size: 80, color: Colors.green)
                          .animate(onPlay: (c) => c.repeat())
                          .scale(duration: 1.seconds, begin: const Offset(1, 1), end: const Offset(1.2, 1.2))
                          .then()
                          .scale(duration: 1.seconds, begin: const Offset(1.2, 1.2), end: const Offset(1, 1)),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Session Active',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                    ).animate().fadeIn().slideY(begin: 0.2),
                    const SizedBox(height: 8),
                    Text(
                      'Subject: ${session.subjectCode}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _getElapsedTime(session.startTime),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontFeatures: [],
                            letterSpacing: 2,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Elapsed Time'),
                    const SizedBox(height: 40),
                    // Live Stats Placeholder
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStat('Present', '0', Colors.green),
                        _buildStat('Absent', '0', Colors.red),
                        _buildStat('Total', '45', Colors.blue),
                      ],
                    ),
                    const SizedBox(height: 48),
                  ] else ...[
                    const Icon(Icons.class_outlined, size: 100, color: Colors.grey)
                        .animate()
                        .fadeIn(),
                    const SizedBox(height: 24),
                    Text(
                      'No Active Session',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text('Start a session to allow students to mark attendance.'),
                    const SizedBox(height: 48),
                  ],

                  // Controls
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (isSessionActive) {
                          // Stop
                           showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Stop Session?'),
                              content: const Text('Students will no longer be able to mark attendance.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                ElevatedButton(
                                  onPressed: () {
                                    repository.stopSession();
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                  child: const Text('Stop Session'),
                                ),
                              ],
                            ),
                          );
                        } else {
                          // Start
                          repository.startSession('DSA001'); // Hardcoded for prototype
                        }
                      },
                      icon: Icon(isSessionActive ? Icons.stop : Icons.play_arrow),
                      label: Text(isSessionActive ? 'Stop Session' : 'Start Attendance Session'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSessionActive ? Colors.red : AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
