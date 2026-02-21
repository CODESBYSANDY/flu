class AssignmentModel {
  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime dueDate;
  final bool isSubmitted;

  AssignmentModel({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.dueDate,
    this.isSubmitted = false,
  });
}
