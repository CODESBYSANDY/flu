import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';

// Abstract class for Auth Repository
abstract class AuthRepository {
  Future<UserModel> login(String email, String password, UserRole role);
  Future<void> logout();
  Stream<UserModel?> get authStateChanges;
  UserModel? get currentUser;
}

// Mock Implementation
class MockAuthRepository implements AuthRepository {
  UserModel? _currentUser;
  
  // Simple stream controller style for mock (in real app use StreamController)
  // For simplicity using a StateProvider in the implementation details or just mocking the logic
  
  @override
  UserModel? get currentUser => _currentUser;

  @override
  Stream<UserModel?> get authStateChanges => Stream.value(_currentUser);

  @override
  Future<UserModel> login(String email, String password, UserRole role) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Simple mock logic
    if (role == UserRole.student) {
      _currentUser = UserModel(
        id: 'student_001',
        name: 'Student User',
        email: email,
        role: UserRole.student,
        rollNumber: 'CS2024001',
        profileImage: 'https://i.pravatar.cc/150?u=student',
      );
    } else {
      _currentUser = UserModel(
        id: 'teacher_001',
        name: 'Professor Teacher',
        email: email,
        role: UserRole.teacher,
        department: 'Computer Science',
        profileImage: 'https://i.pravatar.cc/150?u=teacher',
      );
    }
    return _currentUser!;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});

// StateNotifier to manage auth state in the app
class AuthNotifier extends StateNotifier<UserModel?> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(null);

  Future<void> login(String email, String password, UserRole role) async {
    try {
      final user = await _repository.login(email, password, role);
      state = user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});
