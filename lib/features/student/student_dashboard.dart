import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../common/app_drawer.dart';
import '../common/dashboard_card.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/timetable_repository.dart';
import 'package:flutter_animate/flutter_animate.dart';

class StudentDashboard extends ConsumerWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final timetableRepo = ref.watch(timetableRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Top University'),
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
              'Hello, ${user?.name.split(' ')[0] ?? 'Student'}! 👋',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
            ).animate().fadeIn().slideX(),
            const SizedBox(height: 16),
            
            // Current Class Card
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
                      color: AppTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: AppTheme.primaryBlue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0,4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('NOW HAPPENING', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                              child: Text('${currentClass.startTime.format(context)} - ${currentClass.endTime.format(context)}', style: const TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(currentClass.subjectName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.white70, size: 16),
                            const SizedBox(width: 4),
                            Text(currentClass.room, style: const TextStyle(color: Colors.white70)),
                            const SizedBox(width: 16),
                            const Icon(Icons.person, color: Colors.white70, size: 16),
                            const SizedBox(width: 4),
                            Text(currentClass.teacherName, style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn().scale();
                } else {
                   return Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: const [
                         Icon(Icons.coffee, color: Colors.brown),
                         SizedBox(width: 12),
                         Text('Free Period / Break', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54)),
                      ],
                    ),
                   ).animate().fadeIn();
                }
              },
            ),

            Text(
              'Dashboard',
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
                  value: '85%',
                  icon: Icons.calendar_today,
                  color: Colors.green,
                  onTap: () => context.push('/student/attendance'),
                ),
                DashboardCard(
                  title: 'Assignments',
                  value: '2 Pending',
                  icon: Icons.assignment,
                  color: Colors.orange,
                  onTap: () {}, // TODO
                ),
                DashboardCard(
                  title: 'CGPA',
                  value: '9.2',
                  icon: Icons.school,
                  color: Colors.purple,
                  onTap: () {},
                ),
                 // Next Class Card
                 FutureBuilder(
                  future: timetableRepo.getNextClass(),
                  builder: (context, snapshot) {
                    final next = snapshot.data;
                    return DashboardCard(
                      title: 'Next Class',
                      value: next != null ? next.startTime.format(context) : 'Done',
                      icon: Icons.access_time,
                      color: Colors.blue,
                      onTap: () {},
                    );
                  }
                 ),
              ],
            ).animate().fadeIn(delay: 200.ms).scale(),
            const SizedBox(height: 24),
            Text(
              'Recent Announcements',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.campaign, color: Colors.red),
                title: const Text('Hackathon Registration Open!'),
                subtitle: const Text('Register before Friday to participate in the annual tech fest.'),
                isThreeLine: true,
              ),
            ).animate().fadeIn(delay: 400.ms),
          ],
        ),
      ),
    );
  }
}
