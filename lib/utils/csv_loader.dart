import 'dart:io';

import '../models/student.dart';

/// Розбирає CSV зі студентами.
///
/// Заголовок: `id,firstName,lastName,birthDate,year,skills,courses,grades`.
/// Списки всередині поля розділені `;`, оцінки мають вигляд `CS101=85;MATH101=72`.
/// Порожні рядки та рядки, що починаються з `#`, ігноруються.
List<Student> parseStudentsCsv(String csv) {
  final lines = csv
      .split(RegExp(r'\r?\n'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty && !l.startsWith('#'))
      .toList();
  if (lines.isEmpty) {
    return <Student>[];
  }

  const expected = <String>[
    'id',
    'firstName',
    'lastName',
    'birthDate',
    'year',
    'skills',
    'courses',
    'grades',
  ];
  final header = lines.first.split(',').map((h) => h.trim()).toList();
  if (header.length != expected.length ||
      !List<int>.generate(
        expected.length,
        (i) => i,
      ).every((i) => header[i] == expected[i])) {
    throw FormatException('Неправильний заголовок CSV: ${lines.first}');
  }

  final students = <Student>[];
  for (var i = 1; i < lines.length; i++) {
    final fields = lines[i].split(',').map((f) => f.trim()).toList();
    if (fields.length != expected.length) {
      throw FormatException(
        'Рядок ${i + 1}: очікувалось ${expected.length} полів, є ${fields.length}',
      );
    }
    try {
      students.add(_parseRow(fields));
    } on FormatException catch (e) {
      throw FormatException('Рядок ${i + 1}: ${e.message}');
    }
  }
  return students;
}

Student _parseRow(List<String> f) {
  List<String> split(String value) =>
      value.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  final student = Student(
    id: f[0],
    firstName: f[1],
    lastName: f[2],
    birthDate: DateTime.parse(f[3]),
    year: int.parse(f[4]),
    skills: split(f[5]),
  );
  for (final courseId in split(f[6])) {
    student.enrollInCourse(courseId);
  }
  for (final pair in split(f[7])) {
    final parts = pair.split('=');
    if (parts.length != 2) {
      throw FormatException('Неправильна оцінка "$pair" (потрібно КУРС=БАЛ)');
    }
    student.addGrade(parts[0], double.parse(parts[1]));
  }
  return student;
}

/// Читає CSV-файл (синхронно).
List<Student> loadStudentsFromCsvFile(String path) =>
    parseStudentsCsv(File(path).readAsStringSync());
