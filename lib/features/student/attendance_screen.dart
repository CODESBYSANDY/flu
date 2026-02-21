import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/attendance_model.dart';
import '../../data/repositories/attendance_repository.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  // Simulated Fingerprint Dialog
  Future<void> _showFingerprintDialog(AttendanceRepository repository, String sessionId) async {
    bool isAuthenticating = false;
    bool isSuccess = false;
    bool isFailure = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  if (isSuccess)
                    const Icon(Icons.check_circle, color: Colors.green, size: 80).animate().scale()
                  else if (isFailure)
                     const Icon(Icons.error, color: Colors.red, size: 80).animate().shake()
                  else
                    const Icon(Icons.fingerprint, size: 80, color: AppTheme.primaryBlue)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .fade(begin: 0.5, end: 1.0, duration: 1.seconds),
                  
                  const SizedBox(height: 24),
                  Text(
                    isSuccess
                        ? 'Authenticated!'
                        : isFailure
                            ? 'Not Recognize'
                            : isAuthenticating
                                ? 'Scanning...'
                                : 'Scan Fingerprint',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSuccess
                        ? 'Attendance Marked Successfully'
                        : isFailure
                            ? 'Try again'
                            : 'Place your finger on the sensor',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  
                  if (!isSuccess && !isFailure && !isAuthenticating)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Simulation Controls
                         TextButton(
                           onPressed: () async {
                              setDialogState(() => isAuthenticating = true);
                              await Future.delayed(const Duration(seconds: 2));
                              setDialogState(() {
                                isAuthenticating = false;
                                isFailure = true;
                              });
                           },
                           child: const Text('Simulate Fail', style: TextStyle(color: Colors.grey)),
                         ),
                         ElevatedButton(
                           onPressed: () async {
                              setDialogState(() => isAuthenticating = true);
                              await Future.delayed(const Duration(seconds: 2));
                              setDialogState(() {
                                isAuthenticating = false;
                                isSuccess = true;
                              });
                              
                              // Mark Attendance in Repo
                              await repository.markAttendance(sessionId, true);

                              await Future.delayed(const Duration(seconds: 1));
                              if (context.mounted) Navigator.pop(context);
                           },
                           child: const Text('Authenticate'),
                         ),
                      ],
                    ),
                    
                  if (isFailure)
                    TextButton(
                      onPressed: () {
                         setDialogState(() => isFailure = false);
                      },
                      child: const Text('Try Again'),
                    )
                ],
              ),
            );
          },
        );
      },
    );
     // Refresh history UI
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(attendanceRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: Column(
        children: [
          // Active Session Card (Reactive)
          StreamBuilder<AttendanceSession?>(
            stream: repository.activeSession,
            builder: (context, snapshot) {
              final session = snapshot.data;
              final isActive = session != null;

              if (!isActive) return const SizedBox.shrink();

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryBlue, AppTheme.lightBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.touch_app, color: Colors.white, size: 40)
                        .animate(onPlay: (controller) => controller.repeat())
                        .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1)),
                    const SizedBox(height: 12),
                    const Text(
                      'Attendance Open',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      session.subjectCode,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _showFingerprintDialog(repository, session.sessionId),
                      icon: const Icon(Icons.fingerprint, color: AppTheme.primaryBlue),
                      label: const Text(
                        'Mark Attendance',
                        style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.primaryBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: -0.2);
            },
          ),

          // History List
          Expanded(
            child: FutureBuilder<List<AttendanceModel>>(
              future: repository.getHistory(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final history = snapshot.data ?? [];

                if (history.isEmpty) {
                  return const Center(child: Text('No attendance history found.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = history[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: item.isPresent ? Colors.green.shade100 : Colors.red.shade100,
                          child: Icon(
                            item.isPresent ? Icons.check : Icons.close,
                            color: item.isPresent ? Colors.green : Colors.red,
                          ),
                        ),
                        title: Text(item.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(DateFormat('MMM dd, yyyy • hh:mm a').format(item.date)),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: item.isPresent ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item.status,
                            style: TextStyle(
                              color: item.isPresent ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: (100 * index).ms).slideX();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
