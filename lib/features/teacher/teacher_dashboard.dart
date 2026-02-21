import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../common/app_drawer.dart';
import '../common/dashboard_card.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/timetable_repository.dart';
import 'package:flutter_animate/flutter_animate.dart';

class TeacherDashboard extends ConsumerWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final timetableRepo = ref.watch(timetableRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Faculty Portal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, Professor ${user?.name.split(' ')[1] ?? ''}!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
            ).animate().fadeIn().slideX(),
            const SizedBox(height: 16),
             // Current Class Card for Teacher
            FutureBuilder(
              future: timetableRepo.getCurrentClass(),
              builder: (context, snapshot) {
                final currentClass = snapshot.data;
                if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox.shrink();
                
                if (currentClass != null) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
                      boxShadow: [
                         BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 10, offset: const Offset(0,4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('CURRENT SESSION', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold, fontSize: 12)),
                             Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                              child: Text('${currentClass.startTime.format(context)} - ${currentClass.endTime.format(context)}', style: const TextStyle(color: AppTheme.primaryBlue)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(currentClass.subjectName, style: const TextStyle(color: Colors.black87, fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                         Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.grey, size: 16),
                            const SizedBox(width: 4),
                            Text(currentClass.room, style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 16),
                         SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => context.push('/teacher/attendance'),
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Start Attendance'),
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: Colors.white),
                          ),
                         )
                      ],
                    ),
                  ).animate().fadeIn().scale();
                } else {
                   return Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                       color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Center(child: Text('No Class Scheduled Right Now', style: TextStyle(color: Colors.grey.shade600))),
                   ).animate().fadeIn();
                }
              },
            ),

            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                DashboardCard(
                  title: 'Attendance',
                  value: 'Control',
                  icon: Icons.touch_app,
                  color: Colors.blue,
                  onTap: () => context.push('/teacher/attendance'),
                ),
                DashboardCard(
                  title: 'Assignments',
                  value: 'Upload',
                  icon: Icons.upload_file,
                  color: Colors.orange,
                  onTap: () => context.push('/teacher/assignments/upload'),
                ),
                DashboardCard(
                  title: 'Pending Requests',
                  value: '5',
                  icon: Icons.notifications_active,
                  color: Colors.red,
                  onTap: () {},
                ),
                 // Next Class Card
                 FutureBuilder(
                  future: timetableRepo.getNextClass(),
                  builder: (context, snapshot) {
                    final next = snapshot.data;
                    return DashboardCard(
                      title: 'Next Class',
                      value: next != null ? '${next.subjectName}\n@ ${next.startTime.format(context)}' : 'Free',
                      icon: Icons.class_,
                      color: Colors.purple,
                      onTap: () {},
                    );
                  }
                 ),
              ],
            ).animate().fadeIn(delay: 200.ms).scale(),
          ],
        ),
      ),
    );
  }
}
