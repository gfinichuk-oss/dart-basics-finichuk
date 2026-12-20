import '../models/course.dart';
import '../models/student.dart';
import '../models/university.dart';
import 'num_extensions.dart';

/// Обробка даних: списки, множини, словники та складні перетворення.
class DataProcessor {
  const DataProcessor._();

  // ---------- Lists ----------

  static List<int> filterEvenNumbers(List<int> numbers) =>
      numbers.where((n) => n.isEven).toList();

  /// Слова (літери/цифри, дозволені ' і - всередині слова) -> кількість входжень.
  static Map<String, int> countWords(String text) {
    final result = <String, int>{};
    final pattern = RegExp(
      r"[\p{L}\p{N}]+(?:['’-][\p{L}\p{N}]+)*",
      unicode: true,
    );
    for (final match in pattern.allMatches(text.toLowerCase())) {
      result.update(match.group(0)!, (count) => count + 1, ifAbsent: () => 1);
    }
    return result;
  }

  /// Рейтинг студентів за GPA (від найвищого). Рівні бали - за прізвищем.
  static List<Map<String, dynamic>> sortStudentsByGPA(List<Student> students) {
    final sorted = List<Student>.of(students)
      ..sort((a, b) {
        final byGpa = b.gpa.compareTo(a.gpa);
        return byGpa != 0 ? byGpa : a.lastName.compareTo(b.lastName);
      });
    return <Map<String, dynamic>>[
      for (var i = 0; i < sorted.length; i++)
        <String, dynamic>{
          'rank': i + 1,
          'id': sorted[i].id,
          'name': sorted[i].fullName,
          'gpa': sorted[i].gpa.roundTo(2),
        },
    ];
  }

  // ---------- Sets ----------

  static Set<String> getUniqueSkills(List<Student> students) =>
      students.expand((s) => s.skills).toSet();

  /// Курси, на які записані ВСІ студенти зі списку (перетин множин).
  static Set<String> findCommonCourses(List<Student> students) {
    if (students.isEmpty) {
      return <String>{};
    }
    var common = students.first.enrolledCourses.toSet();
    for (final student in students.skip(1)) {
      common = common.intersection(student.enrolledCourses.toSet());
    }
    return common;
  }

  // ---------- Maps ----------

  /// Групує студентів за курсом навчання: `'Курс 2' -> [..]`.
  static Map<String, List<Student>> groupStudentsByYear(
    List<Student> students,
  ) {
    final groups = <String, List<Student>>{};
    for (final student in students) {
      groups
          .putIfAbsent('Курс ${student.year}', () => <Student>[])
          .add(student);
    }
    return Map<String, List<Student>>.fromEntries(
      groups.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  /// Середня оцінка по кожному курсу (id курсу -> середнє).
  static Map<String, double> calculateAverageGradesByCourse(
    List<Student> students,
  ) {
    final sums = <String, double>{};
    final counts = <String, int>{};
    for (final student in students) {
      student.grades.forEach((courseId, grade) {
        sums.update(courseId, (s) => s + grade, ifAbsent: () => grade);
        counts.update(courseId, (c) => c + 1, ifAbsent: () => 1);
      });
    }
    return <String, double>{
      for (final entry in sums.entries)
        entry.key: (entry.value / counts[entry.key]!).roundTo(2),
    };
  }

  // ---------- Advanced ----------

  /// Звіт по кожному курсу університету.
  static List<Map<String, dynamic>> generateReport(University university) {
    return <Map<String, dynamic>>[
      for (final Course course in university.courses)
        _courseRow(course, university.getStudentsByCourse(course.id)),
    ];
  }

  static Map<String, dynamic> _courseRow(
    Course course,
    List<Student> enrolled,
  ) {
    final grades = <double>[
      for (final s in enrolled)
        if (s.grades.containsKey(course.id)) s.grades[course.id]!,
    ];
    final average = grades.isEmpty
        ? 0.0
        : grades.reduce((a, b) => a + b) / grades.length;
    final passed = grades.where((g) => g >= Student.passingScore).length;
    return <String, dynamic>{
      'course': course.id,
      'name': course.name,
      'instructor': course.instructor,
      'enrolled': enrolled.length,
      'graded': grades.length,
      'averageGrade': average.roundTo(2),
      'passed': passed,
      'failed': grades.length - passed,
    };
  }
}
