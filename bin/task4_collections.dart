// bin/task4_collections.dart
// Завдання 4: колекції та обробка даних + аналіз CSV (deliverable 4.3).
//
// Запуск: dart run bin/task4_collections.dart
// Результат аналізу зберігається у output/analysis_report.txt
import 'dart:io';

import 'package:dart_basics_finichuk/models/student.dart';
import 'package:dart_basics_finichuk/utils/csv_loader.dart';
import 'package:dart_basics_finichuk/utils/data_processor.dart';
import 'package:dart_basics_finichuk/utils/num_extensions.dart';
import 'package:dart_basics_finichuk/utils/paths.dart';

void main() {
  print('=== Dart Collections & Data Processing Demo ===');

  demonstrateLists();
  demonstrateSets();
  demonstrateMaps();
  demonstrateAdvancedOperations();
  runDataAnalysis();
}

void _section(String title) => print('\n--- $title ---');

void demonstrateLists() {
  _section('Lists: sorting, filtering, map / where / fold / reduce');
  final numbers = <int>[12, 7, 3, 18, 25, 9, 4, 30, 15];
  print('вихідний список:      $numbers');
  print('парні (where):        ${DataProcessor.filterEvenNumbers(numbers)}');
  print('x * 2 (map):          ${numbers.map((n) => n * 2).toList()}');
  print('сума (fold):          ${numbers.fold<int>(0, (a, b) => a + b)}');
  print('максимум (reduce):    ${numbers.reduce((a, b) => a > b ? a : b)}');

  final sortedAsc = List<int>.of(numbers)..sort();
  final sortedDesc = List<int>.of(numbers)..sort((a, b) => b.compareTo(a));
  print('за зростанням:        $sortedAsc');
  print('за спаданням:         $sortedDesc');
  print(
    'перші 3 / останні 2:  ${sortedAsc.take(3).toList()} / ${sortedAsc.skip(sortedAsc.length - 2).toList()}',
  );
  print('takeWhile(<10):       ${sortedAsc.takeWhile((n) => n < 10).toList()}');
  print('firstWhere(>20):      ${numbers.firstWhere((n) => n > 20)}');
  print('індекс max:           ${numbers.indexOf(30)}');

  final words = ['dart', 'flutter', 'git', 'sql', 'docker'];
  words.sort(
    (a, b) =>
        a.length != b.length ? a.length.compareTo(b.length) : a.compareTo(b),
  );
  print('слова за довжиною:    $words');
  print(
    'expand (flatMap):     ${[
      [1, 2],
      [3],
      [4, 5],
    ].expand((l) => l).toList()}',
  );
}

void demonstrateSets() {
  _section('Sets: унікальність, union, intersection, difference');
  final dartTeam = <String>{'dart', 'flutter', 'git', 'firebase'};
  final backTeam = <String>{'sql', 'git', 'docker', 'dart'};
  print('dartTeam:       $dartTeam');
  print('backTeam:       $backTeam');
  print('union:          ${dartTeam.union(backTeam)}');
  print('intersection:   ${dartTeam.intersection(backTeam)}');
  print('difference:     ${dartTeam.difference(backTeam)}');
  print('subset?         ${{'dart', 'git'}.every(dartTeam.contains)}');

  final duplicates = [3, 1, 3, 2, 1, 5, 2];
  print('без дублікатів: ${duplicates.toSet().toList()..sort()}');

  final csvStudents = loadStudentsFromCsvFile(projectPath('data/students.csv'));
  print(
    'унікальні навички всіх студентів (${csvStudents.length} осіб): '
    '${(DataProcessor.getUniqueSkills(csvStudents).toList()..sort())}',
  );
  print(
    'спільні курси S001, S002, S005: '
    '${DataProcessor.findCommonCourses(csvStudents.where((s) => ['S001', 'S002', 'S005'].contains(s.id)).toList())}',
  );
}

void demonstrateMaps() {
  _section('Maps: підрахунок, групування, перетворення');
  const text =
      'Dart це Dart, а Flutter це Dart для мобільних; Flutter використовує Dart';
  final counts = DataProcessor.countWords(text);
  print('частоти слів: $counts');
  final byFrequency = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  print(
    'найчастіше слово: ${byFrequency.first.key} (${byFrequency.first.value} разів)',
  );

  final students = loadStudentsFromCsvFile(projectPath('data/students.csv'));
  final groups = DataProcessor.groupStudentsByYear(students);
  groups.forEach((year, list) {
    print('$year: ${list.map((s) => s.lastName).join(', ')}');
  });

  final perCourse = DataProcessor.calculateAverageGradesByCourse(students);
  print('середні оцінки за курсами: $perCourse');

  final inverted = {for (final e in perCourse.entries) e.value: e.key};
  print('invert (оцінка -> курс): $inverted');
  print(
    'курси з середнім >= 75: ${Map.fromEntries(perCourse.entries.where((e) => e.value >= 75)).keys.toList()}',
  );
}

void demonstrateAdvancedOperations() {
  _section('Advanced: вкладені колекції, власне сортування, records');
  final students = loadStudentsFromCsvFile(projectPath('data/students.csv'));

  // Вкладена колекція: навичка -> список студентів
  final bySkill = <String, List<String>>{};
  for (final s in students) {
    for (final skill in s.skills) {
      bySkill.putIfAbsent(skill, () => <String>[]).add(s.lastName);
    }
  }
  final popular = bySkill.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.length.compareTo(a.value.length);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  print('Топ-5 навичок:');
  for (final entry in popular.take(5)) {
    print(
      '  ${entry.key.padRight(10)} ${entry.value.length}: ${entry.value.join(', ')}',
    );
  }

  // Власне складне сортування: курс навчання (спадання), потім GPA (спадання)
  final custom = List<Student>.of(students)
    ..sort((a, b) {
      final byYear = b.year.compareTo(a.year);
      return byYear != 0 ? byYear : b.gpa.compareTo(a.gpa);
    });
  print('Сортування: курс ↓, GPA ↓:');
  for (final s in custom.take(5)) {
    print('  курс ${s.year}  ${s.fullName.padRight(20)} ${s.gpa.roundTo(1)}');
  }

  // Records як легкі «кортежі» результату
  final (best, worst) = _bestAndWorst(students);
  print(
    'Найкращий: ${best.fullName} (${best.gpa.roundTo(1)}), найслабший: ${worst.fullName} (${worst.gpa.roundTo(1)})',
  );
}

(Student, Student) _bestAndWorst(List<Student> students) {
  final sorted = List<Student>.of(students)
    ..sort((a, b) => b.gpa.compareTo(a.gpa));
  return (sorted.first, sorted.last);
}

/// Deliverable 4.3: Input (CSV) -> Processing -> Output (звіт у консоль і файл).
void runDataAnalysis() {
  _section('DATA ANALYSIS: data/students.csv -> звіт');
  final students = loadStudentsFromCsvFile(projectPath('data/students.csv'));
  final buffer = StringBuffer();

  void line([String text = '']) {
    print(text);
    buffer.writeln(text);
  }

  line('Студентів у вибірці: ${students.length}');
  final avgGpa =
      students.map((s) => s.gpa).reduce((a, b) => a + b) / students.length;
  line('Середній GPA: ${avgGpa.roundTo(2)}');

  line('\nРейтинг за GPA (топ-5):');
  for (final row in DataProcessor.sortStudentsByGPA(students).take(5)) {
    line(
      '  ${row['rank']}. ${(row['name'] as String).padRight(22)} ${row['gpa']}',
    );
  }

  line('\nРозподіл за рівнями успішності:');
  final levels = <String, int>{};
  for (final s in students) {
    levels.update(s.level.label, (c) => c + 1, ifAbsent: () => 1);
  }
  levels.forEach((label, count) {
    line('  ${label.padRight(14)} ${'#' * count} $count');
  });

  line('\nСередні оцінки за курсами:');
  DataProcessor.calculateAverageGradesByCourse(students).forEach((course, avg) {
    line(
      '  ${course.padRight(8)} ${avg.toStringAsFixed(2).padLeft(6)}  ${'=' * (avg / 5).round()}',
    );
  });

  line('\nКурси за кількістю незданих (оцінка < 60):');
  final failures = <String, int>{};
  for (final s in students) {
    s.grades.forEach((course, grade) {
      if (grade < Student.passingScore) {
        failures.update(course, (c) => c + 1, ifAbsent: () => 1);
      }
    });
  }
  line(
    failures.isEmpty
        ? '  немає'
        : '  ${failures.entries.map((e) => '${e.key}: ${e.value}').join(', ')}',
  );

  final stopwatch = Stopwatch()..start();
  for (var i = 0; i < 200; i++) {
    DataProcessor.sortStudentsByGPA(students);
    DataProcessor.calculateAverageGradesByCourse(students);
  }
  stopwatch.stop();
  line(
    '\nPerformance: 200 повторів сортування+агрегації - ${stopwatch.elapsedMilliseconds} мс',
  );

  final outDir = Directory(projectPath('output'));
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }
  final reportFile = File(projectPath('output/analysis_report.txt'));
  reportFile.writeAsStringSync(buffer.toString());
  print('\nЗвіт збережено: output/analysis_report.txt');
}
