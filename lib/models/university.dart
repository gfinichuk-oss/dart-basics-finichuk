import 'course.dart';
import 'student.dart';
import '../utils/num_extensions.dart';

/// Абстрактна «людина» в університеті (базовий клас для inheritance/polymorphism).
abstract class Person {
  Person({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
  });

  final String id;
  final String firstName;
  final String lastName;
  final DateTime birthDate;

  String get fullName => '$firstName $lastName';

  /// Вік на задану дату (окремий метод, щоб його можна було тестувати).
  int ageOn(DateTime date) {
    var years = date.year - birthDate.year;
    final hadBirthday =
        date.month > birthDate.month ||
        (date.month == birthDate.month && date.day >= birthDate.day);
    if (!hadBirthday) {
      years--;
    }
    return years;
  }

  int get age => ageOn(DateTime.now());

  /// Абстрактний getter: кожен підклас повертає свою роль.
  String get role;

  /// Поліморфний метод: поведінка залежить від реального типу об'єкта.
  String describe() => '[$role] $fullName, $age р.';

  @override
  bool operator ==(Object other) =>
      other is Person && other.runtimeType == runtimeType && other.id == id;

  @override
  int get hashCode => Object.hash(runtimeType, id);
}

/// Викладач.
class Professor extends Person {
  Professor({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.birthDate,
    required this.department,
    required this.salary,
    List<String>? taughtCourses,
  }) : _taughtCourses = List<String>.of(taughtCourses ?? const <String>[]) {
    if (salary < 0) {
      throw ArgumentError.value(
        salary,
        'salary',
        'Зарплата не може бути від\'ємною',
      );
    }
  }

  final String department;
  final double salary;
  final List<String> _taughtCourses;

  List<String> get taughtCourses => List<String>.unmodifiable(_taughtCourses);

  @override
  String get role => 'Professor';

  /// Специфічний метод професора: призначити курс.
  void assignCourse(String courseId) {
    if (!_taughtCourses.contains(courseId)) {
      _taughtCourses.add(courseId);
    }
  }

  bool teaches(String courseId) => _taughtCourses.contains(courseId);

  @override
  String toString() =>
      'Professor($fullName, кафедра: $department, курсів: ${_taughtCourses.length})';
}

/// Університет: зберігає студентів, викладачів і курси та реалізує CRUD + бізнес-логіку.
class University {
  University({
    required this.name,
    List<Student>? students,
    List<Professor>? professors,
    List<Course>? courses,
  }) : _students = List<Student>.of(students ?? const <Student>[]),
       _professors = List<Professor>.of(professors ?? const <Professor>[]),
       _courses = List<Course>.of(courses ?? const <Course>[]);

  final String name;
  final List<Student> _students;
  final List<Professor> _professors;
  final List<Course> _courses;

  // Encapsulation: назовні віддаємо лише незмінні копії.
  List<Student> get students => List<Student>.unmodifiable(_students);
  List<Professor> get professors => List<Professor>.unmodifiable(_professors);
  List<Course> get courses => List<Course>.unmodifiable(_courses);

  // ---------- CRUD: студенти ----------

  /// Create.
  void addStudent(Student student) {
    if (findStudentById(student.id) != null) {
      throw ArgumentError.value(
        student.id,
        'student.id',
        'Студент з таким id вже існує',
      );
    }
    _students.add(student);
  }

  /// Read.
  Student? findStudentById(String id) {
    for (final student in _students) {
      if (student.id == id) {
        return student;
      }
    }
    return null;
  }

  /// Update: замінює студента з тим самим id. Повертає false, якщо такого немає.
  bool updateStudent(Student updated) {
    final index = _students.indexWhere((s) => s.id == updated.id);
    if (index == -1) {
      return false;
    }
    _students[index] = updated;
    return true;
  }

  /// Delete. Повертає true, якщо студента видалено.
  bool removeStudent(String studentId) {
    final before = _students.length;
    _students.removeWhere((s) => s.id == studentId);
    return _students.length < before;
  }

  // ---------- викладачі та курси ----------

  void addProfessor(Professor professor) {
    if (_professors.any((p) => p.id == professor.id)) {
      throw ArgumentError.value(
        professor.id,
        'professor.id',
        'Викладач з таким id вже існує',
      );
    }
    _professors.add(professor);
  }

  Professor? findProfessorById(String id) {
    for (final professor in _professors) {
      if (professor.id == id) {
        return professor;
      }
    }
    return null;
  }

  void addCourse(Course course) {
    if (findCourseById(course.id) != null) {
      throw ArgumentError.value(
        course.id,
        'course.id',
        'Курс з таким id вже існує',
      );
    }
    _courses.add(course);
  }

  Course? findCourseById(String id) {
    for (final course in _courses) {
      if (course.id == id) {
        return course;
      }
    }
    return null;
  }

  // ---------- бізнес-логіка ----------

  /// Записує студента на курс, перевіряючи prerequisites.
  ///
  /// Кидає [StateError], якщо студента/курсу немає або умови не виконані.
  void enrollStudent(String studentId, String courseId) {
    final student = findStudentById(studentId);
    final course = findCourseById(courseId);
    if (student == null) {
      throw StateError('Студента $studentId не знайдено');
    }
    if (course == null) {
      throw StateError('Курс $courseId не знайдено');
    }
    if (!course.canStudentEnroll(student)) {
      throw StateError(
        '${student.fullName} не виконав prerequisites курсу ${course.id}: '
        '${course.prerequisites.join(', ')}',
      );
    }
    student.enrollInCourse(courseId);
  }

  List<Student> getStudentsByCourse(String courseId) =>
      _students.where((s) => s.enrolledCourses.contains(courseId)).toList();

  /// Курси, на які студент ще не записаний і для яких виконав prerequisites.
  List<Course> getAvailableCoursesForStudent(String studentId) {
    final student = findStudentById(studentId);
    if (student == null) {
      return <Course>[];
    }
    return _courses
        .where(
          (c) =>
              !student.enrolledCourses.contains(c.id) &&
              c.canStudentEnroll(student),
        )
        .toList();
  }

  /// Зведена статистика по університету.
  Map<String, dynamic> generateStatistics() {
    final withGrades = _students.where((s) => s.grades.isNotEmpty).toList();
    final averageGpa = withGrades.isEmpty
        ? 0.0
        : withGrades.map((s) => s.gpa).reduce((a, b) => a + b) /
              withGrades.length;

    Student? best;
    for (final student in withGrades) {
      if (best == null || student.gpa > best.gpa) {
        best = student;
      }
    }

    final allGrades = _students.expand((s) => s.grades.values).toList();
    final passRate = allGrades.isEmpty
        ? 0.0
        : allGrades.where((g) => g >= Student.passingScore).length /
              allGrades.length *
              100;

    return <String, dynamic>{
      'university': name,
      'students': _students.length,
      'professors': _professors.length,
      'courses': _courses.length,
      'averageGpa': averageGpa.roundTo(2),
      'bestStudent': best?.fullName,
      'passRate': passRate.roundTo(1),
      'studentsPerCourse': <String, int>{
        for (final course in _courses)
          course.id: getStudentsByCourse(course.id).length,
      },
    };
  }

  @override
  String toString() =>
      'University($name: ${_students.length} студентів, ${_professors.length} викладачів, ${_courses.length} курсів)';
}

