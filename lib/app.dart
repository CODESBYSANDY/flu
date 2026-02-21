import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/student/student_dashboard.dart';
import 'features/teacher/teacher_dashboard.dart';
import 'features/student/attendance_screen.dart';
import 'features/student/assignments_screen.dart';
import 'features/teacher/attendance_control_screen.dart';
import 'features/teacher/assignment_upload_screen.dart';
import 'features/common/ai_assistant_screen.dart';
import 'features/student/wellbeing_screen.dart';
import 'data/models/user_model.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Smart Academic Platform',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/student',
        builder: (context, state) => const StudentDashboard(),
        routes: [
           GoRoute(
            path: 'attendance',
            builder: (context, state) => const AttendanceScreen(),
          ),
          GoRoute(
            path: 'assignments',
            builder: (context, state) => const AssignmentsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/teacher',
        builder: (context, state) => const TeacherDashboard(),
        routes: [
           GoRoute(
            path: 'attendance',
            builder: (context, state) => const AttendanceControlScreen(),
          ),
          GoRoute(
            path: 'assignments/upload',
            builder: (context, state) => const AssignmentUploadScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/ai-assistant',
        builder: (context, state) => const AIAssistantScreen(),
      ),
      GoRoute(
        path: '/wellbeing',
        builder: (context, state) => const WellbeingScreen(),
      ),
    ],
    redirect: (context, state) {
      final authState = ref.read(authProvider); // Just Read current state
      final loggedIn = authState != null;
      final loggingIn = state.uri.toString() == '/login';

      if (!loggedIn) return '/login';

      if (loggingIn) {
        if (authState.role == UserRole.student) return '/student';
        if (authState.role == UserRole.teacher) return '/teacher';
      }
      
      return null; 
    },
    refreshListenable: _AuthListenable(ref),
  );
});

class _AuthListenable extends ChangeNotifier {
  final Ref ref;
  _AuthListenable(this.ref) {
    ref.listen<UserModel?>(authProvider, (previous, next) {
      notifyListeners();
    });
  }
}
