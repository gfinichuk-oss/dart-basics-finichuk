import 'student.dart';

/// Навчальний курс.
class Course {
  Course({
    required this.id,
    required this.name,
    required this.description,
    required this.credits,
    required this.instructor,
    List<String>? prerequisites,
  }) : assert(credits > 0, 'Кількість кредитів має бути додатною'),
       prerequisites = List<String>.unmodifiable(
         prerequisites ?? const <String>[],
       );

  final String id;
  final String name;
  final String description;
  final int credits;
  final String instructor;
  final List<String> prerequisites;

  bool hasPrerequisites() => prerequisites.isNotEmpty;

  /// Чи може студент записатися: усі prerequisites складені (оцінка >= 60).
  bool canStudentEnroll(Student student) {
    if (!hasPrerequisites()) {
      return true;
    }
    final passed = student.getPassedCourses().toSet();
    return prerequisites.every(passed.contains);
  }

  @override
  String toString() =>
      'Course($id: $name, $credits кр., викладач: $instructor'
      '${hasPrerequisites() ? ', prerequisites: ${prerequisites.join('+')}' : ''})';
}
