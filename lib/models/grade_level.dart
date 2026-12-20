/// Рівень успішності за 100-бальною шкалою.
///
/// Приклад «enhanced enum» (Dart 2.17+): enum з полями, конструктором і методами.
enum GradeLevel {
  excellent('Відмінно', 90),
  good('Добре', 75),
  satisfactory('Задовільно', 60),
  fail('Незадовільно', 0);

  const GradeLevel(this.label, this.minScore);

  /// Назва рівня українською.
  final String label;

  /// Мінімальний бал, з якого починається цей рівень.
  final double minScore;

  /// Визначає рівень за балом (switch expression + relational patterns, Dart 3).
  static GradeLevel fromScore(double score) => switch (score) {
    >= 90 => GradeLevel.excellent,
    >= 75 => GradeLevel.good,
    >= 60 => GradeLevel.satisfactory,
    _ => GradeLevel.fail,
  };

  /// Чи вважається курс складеним.
  bool get isPassed => this != GradeLevel.fail;
}
