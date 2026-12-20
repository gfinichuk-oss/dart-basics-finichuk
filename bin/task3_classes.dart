// bin/task3_classes.dart
// Завдання 3.3: демонстрація системи управління університетом (ООП).
//
// Запуск: dart run bin/task3_classes.dart
import 'dart:convert';

import 'package:dart_basics_finichuk/models/course.dart';
import 'package:dart_basics_finichuk/models/student.dart';
import 'package:dart_basics_finichuk/models/university.dart';

void main() {
  print('=== University Management System Demo ===');
  runUniversityDemo();
}

void _section(String title) => print('\n--- $title ---');

void runUniversityDemo() {
  // 1. Створюємо університет
  final university = University(name: 'МНТУ ім. Юрія Бугая');
  print('Створено: $university');

  // 2. Додаємо викладачів і студентів
  _section('Викладачі');
  university.addProfessor(
    Professor(
      id: 'P001',
      firstName: 'Олександр',
      lastName: 'Клименко',
      birthDate: DateTime(1980, 5, 20),
      department: 'Комп\'ютерні науки',
      salary: 42000,
    ),
  );
  university.addProfessor(
    Professor(
      id: 'P002',
      firstName: 'Наталія',
      lastName: 'Іваненко',
      birthDate: DateTime(1975, 11, 2),
      department: 'Математика',
      salary: 39000,
    ),
  );
  for (final professor in university.professors) {
    print('  $professor');
  }

  // 3. Створюємо курси (з prerequisites)
  _section('Курси');
  university
    ..addCourse(
      Course(
        id: 'CS101',
        name: 'Основи програмування',
        description: 'Змінні, цикли, функції',
        credits: 5,
        instructor: 'Клименко',
      ),
    )
    ..addCourse(
      Course(
        id: 'MATH101',
        name: 'Вища математика',
        description: 'Границі, похідні, інтеграли',
        credits: 6,
        instructor: 'Іваненко',
      ),
    )
    ..addCourse(
      Course(
        id: 'CS102',
        name: 'Об\'єктно-орієнтоване програмування',
        description: 'Класи, інкапсуляція, наслідування',
        credits: 5,
        instructor: 'Клименко',
        prerequisites: ['CS101'],
      ),
    )
    ..addCourse(
      Course(
        id: 'MOB301',
        name: 'Мобільна розробка (Flutter)',
        description: 'Віджети, стан, навігація',
        credits: 6,
        instructor: 'Клименко',
        prerequisites: ['CS101', 'CS102'],
      ),
    );
  for (final course in university.courses) {
    print('  $course');
  }
  university.findProfessorById('P001')!
    ..assignCourse('CS101')
    ..assignCourse('CS102')
    ..assignCourse('MOB301');
  university.findProfessorById('P002')!.assignCourse('MATH101');

  // 4. Додаємо студентів та записуємо на курси
  _section('Студенти');
  final students = <Student>[
    Student(
      id: 'S001',
      firstName: 'Григорій',
      lastName: 'Фінічук',
      birthDate: DateTime(2006, 4, 12),
      year: 2,
      skills: ['dart', 'git'],
    ),
    Student(
      id: 'S002',
      firstName: 'Олена',
      lastName: 'Коваленко',
      birthDate: DateTime(2005, 3, 14),
      year: 3,
      skills: ['flutter'],
    ),
    Student(
      id: 'S003',
      firstName: 'Максим',
      lastName: 'Шевченко',
      birthDate: DateTime(2007, 7, 22),
      year: 1,
    ),
    Student(
      id: 'S004',
      firstName: 'Софія',
      lastName: 'Бондаренко',
      birthDate: DateTime(2006, 1, 9),
      year: 2,
      skills: ['python'],
    ),
  ];
  students.forEach(university.addStudent);
  for (final student in university.students) {
    print('  $student');
  }

  _section('Запис на курси (бізнес-логіка prerequisites)');
  for (final id in ['S001', 'S002', 'S003', 'S004']) {
    university.enrollStudent(id, 'CS101');
  }
  university.enrollStudent('S001', 'MATH101');
  university.enrollStudent('S003', 'MATH101');
  print(
    'Усі записані на CS101: ${university.getStudentsByCourse('CS101').map((s) => s.lastName).join(', ')}',
  );

  // Спроба записатися на CS102 без складеного CS101 - має бути відмова
  try {
    university.enrollStudent('S001', 'CS102');
  } on StateError catch (e) {
    print('Очікувана відмова: ${e.message}');
  }

  // 5. Додаємо оцінки
  _section('Оцінки');
  final grades = <String, Map<String, double>>{
    'S001': {'CS101': 88, 'MATH101': 74},
    'S002': {'CS101': 95},
    'S003': {'CS101': 52, 'MATH101': 61},
    'S004': {'CS101': 79},
  };
  grades.forEach((studentId, byCourse) {
    byCourse.forEach((courseId, grade) {
      university.findStudentById(studentId)!.addGrade(courseId, grade);
    });
  });
  for (final student in university.students) {
    print(
      '  ${student.fullName.padRight(20)} GPA=${student.gpa.toStringAsFixed(1).padLeft(5)}  '
      'рівень: ${student.level.label.padRight(12)} складено: ${student.getPassedCourses()}',
    );
  }

  // Тепер S001 склав CS101 - можна записати на CS102
  university.enrollStudent('S001', 'CS102');
  university.findStudentById('S001')!.addGrade('CS102', 91);
  print(
    'Після CS101=88: ${university.findStudentById('S001')!.fullName} записаний на CS102 і має 91',
  );
  print(
    'Доступні курси для S002: ${university.getAvailableCoursesForStudent('S002').map((c) => c.id).toList()}',
  );

  // Некоректні дані
  try {
    university.findStudentById('S002')!.addGrade('CS101', 150);
  } on ArgumentError catch (e) {
    print('Оцінка 150 відхилена: ${e.message}');
  }
  try {
    university.findStudentById('S002')!.addGrade('MATH101', 80);
  } on StateError catch (e) {
    print('Оцінка без запису на курс відхилена: ${e.message}');
  }

  // 6. CRUD: оновлення та видалення
  _section('CRUD');
  final removedExisting = university.removeStudent('S003');
  final removedMissing = university.removeStudent('S999');
  print(
    'removeStudent(S003) = $removedExisting, removeStudent(S999) = $removedMissing',
  );
  print('findStudentById(S003) = ${university.findStudentById('S003')}');
  try {
    university.addStudent(students.first);
  } on ArgumentError catch (e) {
    print('Дублікат id відхилено: ${e.message}');
  }

  // Inheritance + polymorphism: Student і Professor - це Person
  _section('Поліморфізм (List<Person>)');
  final people = <Person>[...university.professors, ...university.students];
  for (final person in people) {
    print(
      '  ${person.describe()}',
    ); // describe() викликає role певного підкласу
  }

  // JSON-серіалізація
  _section('JSON (toJson / fromJson)');
  final json = jsonEncode(university.findStudentById('S001')!.toJson());
  print(json);
  final restored = Student.fromJson(jsonDecode(json) as Map<String, dynamic>);
  print('Відновлено з JSON: $restored, оцінки: ${restored.grades}');

  // Статистика
  _section('Статистика університету');
  final stats = university.generateStatistics();
  stats.forEach((key, value) => print('  ${key.padRight(18)} $value'));
}
