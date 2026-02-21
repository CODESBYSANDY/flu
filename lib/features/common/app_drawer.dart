import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/theme/app_theme.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null) return const SizedBox.shrink();

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryBlue),
            accountName: Text(user.name),
            accountEmail: Text(user.email),
            currentAccountPicture: CircleAvatar(
              backgroundImage: user.profileImage != null
                  ? NetworkImage(user.profileImage!)
                  : null,
              child: user.profileImage == null
                  ? Text(user.name[0], style: const TextStyle(fontSize: 24))
                  : null,
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  onTap: () => context.go(user.isStudent ? '/student' : '/teacher'),
                ),
                if (user.isStudent) ...[
                  _buildDrawerItem(
                    context,
                    icon: Icons.calendar_today,
                    title: 'Attendance',
                    onTap: () {}, // TODO: Navigate to Attendance
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.assignment,
                    title: 'Assignments',
                    onTap: () {}, // TODO: Navigate to Assignments
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.grade,
                    title: 'Exams & Results',
                    onTap: () {},
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.note_add,
                    title: 'Requests',
                    onTap: () {},
                  ),
                ],
                if (user.isTeacher) ...[
                  _buildDrawerItem(
                    context,
                    icon: Icons.edit_calendar,
                    title: 'Attendance Control',
                    onTap: () {}, // TODO: Navigate to Attendance Control
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.upload_file,
                    title: 'Upload Assignments',
                    onTap: () {}, // TODO: Navigate to Upload
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.check_circle,
                    title: 'Approve Requests',
                    onTap: () {},
                  ),
                ],
                const Divider(),
                _buildDrawerItem(
                  context,
                  icon: Icons.chat,
                  title: 'AI Assistant',
                  onTap: () => context.push('/ai-assistant'),
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.person,
                  title: 'Profile',
                  onTap: () {},
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.self_improvement,
                  title: 'Digital Wellbeing',
                  onTap: () => context.push('/wellbeing'),
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.settings,
                  title: 'Settings',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const Divider(),
          _buildDrawerItem(
            context,
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {
              ref.read(authProvider.notifier).logout();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryBlue),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      onTap: onTap,
    );
  }
}
