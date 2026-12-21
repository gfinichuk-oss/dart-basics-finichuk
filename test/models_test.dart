import 'package:dart_basics_finichuk/models/course.dart';
import 'package:dart_basics_finichuk/models/grade_level.dart';
import 'package:dart_basics_finichuk/models/student.dart';
import 'package:dart_basics_finichuk/models/university.dart';
import 'package:test/test.dart';

Student makeStudent({String id = 'S1', int year = 1}) => Student(
  id: id,
  firstName: 'Іван',
  lastName: 'Петренко',
  birthDate: DateTime(2005, 6, 15),
  year: year,
);

void main() {
  group('Person / Student', () {
    test('fullName склеює ім\'я та прізвище', () {
      expect(makeStudent().fullName, equals('Іван Петренко'));
    });

    test('ageOn враховує, чи був уже день народження', () {
      final student = makeStudent();
      expect(student.ageOn(DateTime(2025, 6, 14)), equals(19));
      expect(student.ageOn(DateTime(2025, 6, 15)), equals(20));
      expect(student.ageOn(DateTime(2026, 1, 1)), equals(20));
    });

    test('role - поліморфний getter', () {
      final people = <Person>[
        makeStudent(),
        Professor(
          id: 'P1',
          firstName: 'Олег',
          lastName: 'Мельник',
          birthDate: DateTime(1975, 1, 1),
          department: 'CS',
          salary: 30000,
        ),
      ];
      expect(
        people.map((p) => p.role).toList(),
        equals(['Student', 'Professor']),
      );
      expect(people.first.describe(), contains('[Student]'));
    });

    test('GPA без оцінок дорівнює 0', () {
      expect(makeStudent().gpa, equals(0.0));
    });

    test('GPA - середнє арифметичне оцінок', () {
      final student = makeStudent()
        ..enrollInCourse('A')
        ..enrollInCourse('B')
        ..addGrade('A', 90)
        ..addGrade('B', 70);
      expect(student.gpa, equals(80.0));
    });

    test('enrollInCourse не створює дублікатів', () {
      final student = makeStudent()
        ..enrollInCourse('A')
        ..enrollInCourse('A');
      expect(student.enrolledCourses, equals(['A']));
    });

    test('enrollInCourse відхиляє порожній id', () {
      expect(() => makeStudent().enrollInCourse('  '), throwsArgumentError);
    });

    test('addGrade вимагає запису на курс', () {
      expect(() => makeStudent().addGrade('A', 80), throwsStateError);
    });

    test('addGrade перевіряє діапазон 0-100', () {
      final student = makeStudent()..enrollInCourse('A');
      expect(() => student.addGrade('A', 101), throwsArgumentError);
      expect(() => student.addGrade('A', -1), throwsArgumentError);
    });

    test('getPassedCourses повертає курси з оцінкою >= 60', () {
      final student = makeStudent()
        ..enrollInCourse('A')
        ..enrollInCourse('B')
        ..enrollInCourse('C')
        ..addGrade('A', 60)
        ..addGrade('B', 59.9)
        ..addGrade('C', 100);
      expect(student.getPassedCourses(), equals(['A', 'C']));
    });

    test('колекції студента захищені від зовнішніх змін (encapsulation)', () {
      final student = makeStudent()..enrollInCourse('A');
      expect(() => student.enrolledCourses.add('HACK'), throwsUnsupportedError);
      expect(() => student.grades['A'] = 100, throwsUnsupportedError);
    });

    test('toJson / fromJson - round trip', () {
      final student =
          Student(
              id: 'S9',
              firstName: 'Анна',
              lastName: 'Коваль',
              birthDate: DateTime(2006, 2, 3),
              year: 3,
              skills: ['dart'],
            )
            ..enrollInCourse('CS101')
            ..addGrade('CS101', 88.5);
      final restored = Student.fromJson(student.toJson());
      expect(restored.id, equals('S9'));
      expect(restored.year, equals(3));
      expect(restored.birthDate, equals(DateTime(2006, 2, 3)));
      expect(restored.grades, equals({'CS101': 88.5}));
      expect(restored.skills, equals(['dart']));
      expect(restored, equals(student)); // == за id та типом
    });
  });

  group('GradeLevel', () {
    test('fromScore визначає рівень за межами', () {
      expect(GradeLevel.fromScore(95), equals(GradeLevel.excellent));
      expect(GradeLevel.fromScore(90), equals(GradeLevel.excellent));
      expect(GradeLevel.fromScore(75), equals(GradeLevel.good));
      expect(GradeLevel.fromScore(60), equals(GradeLevel.satisfactory));
      expect(GradeLevel.fromScore(59.99), equals(GradeLevel.fail));
    });

    test('isPassed', () {
      expect(GradeLevel.good.isPassed, isTrue);
      expect(GradeLevel.fail.isPassed, isFalse);
    });
  });

  group('Course', () {
    final programming = Course(
      id: 'CS101',
      name: 'Програмування',
      description: '...',
      credits: 5,
      instructor: 'Клименко',
    );
    final oop = Course(
      id: 'CS102',
      name: 'ООП',
      description: '...',
      credits: 5,
      instructor: 'Клименко',
      prerequisites: ['CS101'],
    );

    test('hasPrerequisites', () {
      expect(programming.hasPrerequisites(), isFalse);
      expect(oop.hasPrerequisites(), isTrue);
    });

    test('курс без prerequisites доступний усім', () {
      expect(programming.canStudentEnroll(makeStudent()), isTrue);
    });

    test('canStudentEnroll вимагає складених prerequisites', () {
      final student = makeStudent()..enrollInCourse('CS101');
      expect(oop.canStudentEnroll(student), isFalse);
      student.addGrade('CS101', 59);
      expect(oop.canStudentEnroll(student), isFalse);
      student.addGrade('CS101', 61);
      expect(oop.canStudentEnroll(student), isTrue);
    });
  });

  group('Professor', () {
    test('assignCourse не дублює курси', () {
      final professor =
          Professor(
              id: 'P1',
              firstName: 'Олег',
              lastName: 'Мельник',
              birthDate: DateTime(1975, 1, 1),
              department: 'CS',
              salary: 30000,
            )
            ..assignCourse('CS101')
            ..assignCourse('CS101');
      expect(professor.taughtCourses, equals(['CS101']));
      expect(professor.teaches('CS101'), isTrue);
      expect(professor.teaches('X'), isFalse);
    });

    test('від\'ємна зарплата - помилка', () {
      expect(
        () => Professor(
          id: 'P2',
          firstName: 'A',
          lastName: 'B',
          birthDate: DateTime(1980),
          department: 'CS',
          salary: -1,
        ),
        throwsArgumentError,
      );
    });
  });

  group('University (CRUD + бізнес-логіка)', () {
    late University university;

    setUp(() {
      university = University(name: 'Тестовий університет')
        ..addCourse(
          Course(
            id: 'CS101',
            name: 'P',
            description: '',
            credits: 5,
            instructor: 'X',
          ),
        )
        ..addCourse(
          Course(
            id: 'CS102',
            name: 'OOP',
            description: '',
            credits: 5,
            instructor: 'X',
            prerequisites: ['CS101'],
          ),
        )
        ..addStudent(makeStudent(id: 'S1'))
        ..addStudent(makeStudent(id: 'S2', year: 2));
    });

    test('addStudent забороняє дублікати id', () {
      expect(
        () => university.addStudent(makeStudent(id: 'S1')),
        throwsArgumentError,
      );
    });

    test('findStudentById повертає null, якщо немає', () {
      expect(university.findStudentById('S1'), isNotNull);
      expect(university.findStudentById('NOPE'), isNull);
    });

    test('removeStudent повертає true/false', () {
      expect(university.removeStudent('S1'), isTrue);
      expect(university.removeStudent('S1'), isFalse);
      expect(university.students.length, equals(1));
    });

    test('updateStudent замінює запис за id', () {
      final replacement = Student(
        id: 'S1',
        firstName: 'Новий',
        lastName: 'Студент',
        birthDate: DateTime(2000),
      );
      expect(university.updateStudent(replacement), isTrue);
      expect(university.findStudentById('S1')!.firstName, equals('Новий'));
      expect(university.updateStudent(makeStudent(id: 'ZZZ')), isFalse);
    });

    test('enrollStudent перевіряє prerequisites', () {
      expect(() => university.enrollStudent('S1', 'CS102'), throwsStateError);
      university.enrollStudent('S1', 'CS101');
      university.findStudentById('S1')!.addGrade('CS101', 80);
      university.enrollStudent('S1', 'CS102');
      expect(
        university.getStudentsByCourse('CS102').map((s) => s.id).toList(),
        equals(['S1']),
      );
    });

    test('enrollStudent кидає помилку для невідомих id', () {
      expect(() => university.enrollStudent('NOPE', 'CS101'), throwsStateError);
      expect(() => university.enrollStudent('S1', 'NOPE'), throwsStateError);
    });

    test('getAvailableCoursesForStudent', () {
      expect(
        university
            .getAvailableCoursesForStudent('S1')
            .map((c) => c.id)
            .toList(),
        equals(['CS101']),
      );
      expect(university.getAvailableCoursesForStudent('NOPE'), isEmpty);
    });

    test('generateStatistics рахує середній GPA та pass rate', () {
      university
        ..enrollStudent('S1', 'CS101')
        ..enrollStudent('S2', 'CS101');
      university.findStudentById('S1')!.addGrade('CS101', 90);
      university.findStudentById('S2')!.addGrade('CS101', 50);
      final stats = university.generateStatistics();
      expect(stats['students'], equals(2));
      expect(stats['courses'], equals(2));
      expect(stats['averageGpa'], equals(70.0));
      expect(stats['passRate'], equals(50.0));
      expect(stats['bestStudent'], equals('Іван Петренко'));
      expect(stats['studentsPerCourse'], equals({'CS101': 2, 'CS102': 0}));
    });

    test('порожній університет не ламає статистику', () {
      final stats = University(name: 'Порожній').generateStatistics();
      expect(stats['averageGpa'], equals(0.0));
      expect(stats['bestStudent'], isNull);
    });
  });
}
