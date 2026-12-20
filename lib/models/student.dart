import 'grade_level.dart';
import 'university.dart' show Person;
import '../utils/num_extensions.dart';

/// Студент. Успадковує [Person] і додає курси, оцінки та навички.
class Student extends Person {
  Student({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.birthDate,
    List<String>? enrolledCourses,
    Map<String, double>? grades,
    List<String>? skills,
    this.year = 1,
  }) : assert(year >= 1, 'Курс навчання починається з 1'),
       _enrolledCourses = List<String>.of(enrolledCourses ?? const <String>[]),
       _grades = Map<String, double>.of(grades ?? const <String, double>{}),
       _skills = List<String>.of(skills ?? const <String>[]);

  /// Мінімальний бал, з якого курс вважається складеним.
  static const double passingScore = 60;

  /// Курс навчання (1-6).
  final int year;

  final List<String> _enrolledCourses;
  final Map<String, double> _grades;
  final List<String> _skills;

  // Encapsulation: приватні колекції + незмінні «вікна» назовні.
  List<String> get enrolledCourses =>
      List<String>.unmodifiable(_enrolledCourses);
  Map<String, double> get grades => Map<String, double>.unmodifiable(_grades);
  List<String> get skills => List<String>.unmodifiable(_skills);

  @override
  String get role => 'Student';

  /// Середній бал (0-100) за всіма виставленими оцінками. Без оцінок - 0.
  double get gpa {
    if (_grades.isEmpty) {
      return 0;
    }
    return _grades.values.reduce((a, b) => a + b) / _grades.length;
  }

  GradeLevel get level => GradeLevel.fromScore(gpa);

  /// Записати на курс (повторний запис ігнорується).
  void enrollInCourse(String courseId) {
    if (courseId.trim().isEmpty) {
      throw ArgumentError.value(courseId, 'courseId', 'Порожній id курсу');
    }
    if (!_enrolledCourses.contains(courseId)) {
      _enrolledCourses.add(courseId);
    }
  }

  /// Виставити оцінку. Студент має бути записаний на курс, бал - у межах 0-100.
  void addGrade(String courseId, double grade) {
    if (!_enrolledCourses.contains(courseId)) {
      throw StateError('Студент $fullName не записаний на курс $courseId');
    }
    if (grade < 0 || grade > 100) {
      throw ArgumentError.value(
        grade,
        'grade',
        'Оцінка має бути в межах 0-100',
      );
    }
    _grades[courseId] = grade;
  }

  void addSkill(String skill) {
    final normalized = skill.trim();
    if (normalized.isNotEmpty && !_skills.contains(normalized)) {
      _skills.add(normalized);
    }
  }

  /// Курси, складені на оцінку не нижче [passingScore].
  List<String> getPassedCourses() => _grades.entries
      .where((e) => e.value >= passingScore)
      .map((e) => e.key)
      .toList();

  @override
  String toString() =>
      'Student($id, $fullName, $age р., курс $year, GPA: ${gpa.roundTo(1)})';

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'birthDate': birthDate.toIso8601String(),
    'year': year,
    'enrolledCourses': _enrolledCourses,
    'grades': _grades,
    'skills': _skills,
  };

  factory Student.fromJson(Map<String, dynamic> json) {
    final rawGrades = json['grades'] as Map<String, dynamic>?;
    return Student(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      birthDate: DateTime.parse(json['birthDate'] as String),
      year: (json['year'] as num?)?.toInt() ?? 1,
      enrolledCourses: (json['enrolledCourses'] as List<dynamic>?)
          ?.cast<String>(),
      skills: (json['skills'] as List<dynamic>?)?.cast<String>(),
      grades: rawGrades?.map(
        (k, v) => MapEntry<String, double>(k, (v as num).toDouble()),
      ),
    );
  }
}
