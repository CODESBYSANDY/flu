import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/assignment_model.dart';
import 'package:uuid/uuid.dart';

abstract class AssignmentRepository {
  Future<List<AssignmentModel>> getAssignments();
  Future<void> submitAssignment(String id);
  Future<void> createAssignment(String title, String description, String subject, DateTime dueDate);
}

class MockAssignmentRepository implements AssignmentRepository {
  final List<AssignmentModel> _assignments = [
    AssignmentModel(
      id: '1',
      title: 'Linked List Implementation',
      description: 'Implement a doubly linked list in C++.',
      subject: 'Data Structures',
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    AssignmentModel(
      id: '2',
      title: 'ER Diagram Design',
      description: 'Design an ER diagram for a Library Management System.',
      subject: 'DBMS',
      dueDate: DateTime.now().add(const Duration(days: 5)),
    ),
  ];

  @override
  Future<List<AssignmentModel>> getAssignments() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _assignments;
  }

  @override
  Future<void> submitAssignment(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _assignments.indexWhere((element) => element.id == id);
    if (index != -1) {
      _assignments[index] = AssignmentModel(
        id: _assignments[index].id,
        title: _assignments[index].title,
        description: _assignments[index].description,
        subject: _assignments[index].subject,
        dueDate: _assignments[index].dueDate,
        isSubmitted: true,
      );
    }
  }

  @override
  Future<void> createAssignment(String title, String description, String subject, DateTime dueDate) async {
     await Future.delayed(const Duration(seconds: 1));
     _assignments.add(AssignmentModel(
       id: const Uuid().v4(),
       title: title,
       description: description,
       subject: subject,
       dueDate: dueDate,
     ));
  }
}

final assignmentRepositoryProvider = Provider<AssignmentRepository>((ref) {
  return MockAssignmentRepository();
});
