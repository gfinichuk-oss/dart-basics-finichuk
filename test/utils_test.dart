import 'package:dart_basics_finichuk/models/student.dart';
import 'package:dart_basics_finichuk/utils/calculator.dart';
import 'package:dart_basics_finichuk/utils/csv_loader.dart';
import 'package:dart_basics_finichuk/utils/data_processor.dart';
import 'package:dart_basics_finichuk/utils/num_extensions.dart';
import 'package:dart_basics_finichuk/utils/text_analyzer.dart';
import 'package:test/test.dart';

Student student(
  String id, {
  int year = 1,
  List<String> courses = const [],
  Map<String, double> grades = const {},
  List<String> skills = const [],
}) {
  final s = Student(
    id: id,
    firstName: 'Ім$id',
    lastName: 'Прізв$id',
    birthDate: DateTime(2005, 1, 1),
    year: year,
    skills: skills,
  );
  for (final c in courses) {
    s.enrollInCourse(c);
  }
  grades.forEach(s.addGrade);
  return s;
}

void main() {
  group('Calculator', () {
    test('базові операції', () {
      expect(Calculator.add(2, 3), equals(5.0));
      expect(Calculator.subtract(2, 3), equals(-1.0));
      expect(Calculator.multiply(4, 2.5), equals(10.0));
      expect(Calculator.divide(7, 2), equals(3.5));
      expect(Calculator.modulo(17, 5), equals(2.0));
      expect(Calculator.power(2, 10), equals(1024.0));
      expect(Calculator.squareRoot(144), equals(12.0));
      expect(Calculator.percentOf(15, 200), equals(30.0));
    });

    test('ділення на нуль і корінь з від\'ємного - CalculatorException', () {
      expect(
        () => Calculator.divide(1, 0),
        throwsA(isA<CalculatorException>()),
      );
      expect(
        () => Calculator.modulo(1, 0),
        throwsA(isA<CalculatorException>()),
      );
      expect(
        () => Calculator.squareRoot(-4),
        throwsA(isA<CalculatorException>()),
      );
    });

    test('evaluate враховує пріоритет операцій і дужки', () {
      expect(Calculator.evaluate('2 + 3 * 4'), equals(14.0));
      expect(Calculator.evaluate('(2 + 3) * 4'), equals(20.0));
      expect(Calculator.evaluate('100 - 15 * (3 + 2) / 5'), equals(85.0));
      expect(Calculator.evaluate('10 / 4'), equals(2.5));
    });

    test('evaluate: степінь, унарний мінус, функції', () {
      expect(Calculator.evaluate('2 ^ 10'), equals(1024.0));
      expect(Calculator.evaluate('-2 ^ 2'), equals(-4.0));
      expect(Calculator.evaluate('2 ^ -1'), equals(0.5));
      expect(
        Calculator.evaluate('2 ^ 3 ^ 2'),
        equals(512.0),
      ); // право-асоціативний
      expect(Calculator.evaluate('sqrt(144) + abs(-5)'), equals(17.0));
    });

    test('evaluate: помилки у виразі', () {
      for (final bad in [
        '',
        '2 + * 3',
        '(1 + 2',
        '1 / 0',
        'foo(3)',
        '2 2',
        'abc',
      ]) {
        expect(
          () => Calculator.evaluate(bad),
          throwsA(isA<CalculatorException>()),
          reason: 'вираз "$bad"',
        );
      }
    });

    test('format прибирає зайві нулі', () {
      expect(Calculator.format(7.0), equals('7'));
      expect(Calculator.format(0.5), equals('0.5'));
      expect(Calculator.format(2.0 / 3), equals('0.6666666667'));
    });
  });

  group('utility-функції (завдання 2.2)', () {
    test('calculateSum', () => expect(calculateSum(2, 3), equals(5)));

    test('calculateAverage', () {
      expect(calculateAverage([1, 2, 3, 4]), equals(2.5));
      expect(() => calculateAverage([]), throwsArgumentError);
    });

    test('formatName: optional та named параметри', () {
      expect(formatName('Іван', 'Петренко'), equals('Іван Петренко'));
      expect(
        formatName('Іван', 'Петренко', middleName: 'Олегович'),
        equals('Іван Олегович Петренко'),
      );
      expect(
        formatName('Іван', 'Петренко', uppercase: true),
        equals('ІВАН ПЕТРЕНКО'),
      );
      expect(
        formatName('Іван', 'Петренко', middleName: ''),
        equals('Іван Петренко'),
      );
    });

    test('fibonacci', () {
      expect(
        List<int>.generate(10, fibonacci),
        equals([0, 1, 1, 2, 3, 5, 8, 13, 21, 34]),
      );
      expect(fibonacciIterative(30), equals(fibonacci(30)));
      expect(() => fibonacci(-1), throwsArgumentError);
    });

    test('factorial', () {
      expect(factorial(0), equals(1));
      expect(factorial(5), equals(120));
      expect(factorial(20), equals(2432902008176640000));
      expect(() => factorial(21), throwsRangeError);
      expect(() => factorial(-1), throwsArgumentError);
    });
  });

  group('DoubleRounding', () {
    test('roundTo', () {
      expect(3.14159.roundTo(2), equals(3.14));
      expect(2.5.roundTo(0), equals(3.0));
      expect(() => 1.0.roundTo(-1), throwsArgumentError);
    });
  });

  group('TextAnalyzer', () {
    test('порожній текст', () {
      final result = analyzeText('');
      expect(result.words, equals(0));
      expect(result.lines, equals(0));
      expect(result.averageWordLength, equals(0.0));
    });

    test('підрахунок слів, речень і частот', () {
      final result = analyzeText('Dart це Dart. Flutter це Dart!', top: 2);
      expect(result.words, equals(6));
      expect(result.uniqueWords, equals(3));
      expect(result.sentences, equals(2));
      expect(result.longestWord, equals('flutter'));
      expect(result.topWords.first.key, equals('dart'));
      expect(result.topWords.first.value, equals(3));
      expect(result.topWords.length, equals(2));
    });
  });

  group('DataProcessor', () {
    test('filterEvenNumbers', () {
      expect(
        DataProcessor.filterEvenNumbers([1, 2, 3, 4, 5, 6]),
        equals([2, 4, 6]),
      );
      expect(DataProcessor.filterEvenNumbers([]), isEmpty);
    });

    test('countWords ігнорує регістр і пунктуацію, розуміє кирилицю', () {
      expect(
        DataProcessor.countWords('Привіт, привіт! П\'ять слів.'),
        equals({'привіт': 2, 'п\'ять': 1, 'слів': 1}),
      );
    });

    test('sortStudentsByGPA - від найвищого, нічия за прізвищем', () {
      final list = [
        student('A', courses: ['X'], grades: {'X': 70}),
        student('B', courses: ['X'], grades: {'X': 95}),
        student('C', courses: ['X'], grades: {'X': 70}),
      ];
      final ranking = DataProcessor.sortStudentsByGPA(list);
      expect(ranking.map((r) => r['id']).toList(), equals(['B', 'A', 'C']));
      expect(ranking.first['rank'], equals(1));
    });

    test('getUniqueSkills', () {
      final list = [
        student('A', skills: ['dart', 'git']),
        student('B', skills: ['git', 'sql']),
      ];
      expect(
        DataProcessor.getUniqueSkills(list),
        equals({'dart', 'git', 'sql'}),
      );
    });

    test('findCommonCourses - перетин', () {
      final list = [
        student('A', courses: ['X', 'Y', 'Z']),
        student('B', courses: ['Y', 'Z']),
        student('C', courses: ['Z', 'Y', 'W']),
      ];
      expect(DataProcessor.findCommonCourses(list), equals({'Y', 'Z'}));
      expect(DataProcessor.findCommonCourses([]), isEmpty);
    });

    test('groupStudentsByYear', () {
      final groups = DataProcessor.groupStudentsByYear([
        student('A', year: 2),
        student('B', year: 1),
        student('C', year: 2),
      ]);
      expect(groups.keys.toList(), equals(['Курс 1', 'Курс 2']));
      expect(groups['Курс 2']!.length, equals(2));
    });

    test('calculateAverageGradesByCourse', () {
      final list = [
        student('A', courses: ['X', 'Y'], grades: {'X': 80, 'Y': 60}),
        student('B', courses: ['X'], grades: {'X': 90}),
      ];
      expect(
        DataProcessor.calculateAverageGradesByCourse(list),
        equals({'X': 85.0, 'Y': 60.0}),
      );
    });
  });

  group('CSV loader', () {
    const csv = '''
# коментар
id,firstName,lastName,birthDate,year,skills,courses,grades
S1,Олена,Коваленко,2005-03-14,3,dart;git,CS101;CS102,CS101=92;CS102=88.5
S2,Максим,Шевченко,2006-07-22,2,,CS101,
''';

    test('розбирає студентів, курси, оцінки та навички', () {
      final students = parseStudentsCsv(csv);
      expect(students.length, equals(2));
      expect(students[0].fullName, equals('Олена Коваленко'));
      expect(students[0].year, equals(3));
      expect(students[0].skills, equals(['dart', 'git']));
      expect(students[0].grades, equals({'CS101': 92.0, 'CS102': 88.5}));
      expect(students[1].skills, isEmpty);
      expect(students[1].grades, isEmpty);
      expect(students[1].enrolledCourses, equals(['CS101']));
    });

    test('порожній CSV дає порожній список', () {
      expect(parseStudentsCsv(''), isEmpty);
    });

    test('неправильний заголовок - FormatException', () {
      expect(() => parseStudentsCsv('a,b,c\n1,2,3'), throwsFormatException);
    });

    test('неправильна кількість полів вказує номер рядка', () {
      const bad =
          'id,firstName,lastName,birthDate,year,skills,courses,grades\nS1,A,B';
      expect(() => parseStudentsCsv(bad), throwsFormatException);
    });
  });
}
