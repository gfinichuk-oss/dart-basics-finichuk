// bin/task1_variables.dart
// Завдання 2.1: змінні, типи даних, null safety (+ сучасні можливості Dart 3).
//
// Запуск: dart run bin/task1_variables.dart
import 'dart:math' as math;

import 'package:dart_basics_finichuk/models/grade_level.dart';

void main() {
  print('=== Dart Variables & Types Demo ===');

  demonstrateNumbers();
  demonstrateStrings();
  demonstrateBooleans();
  demonstrateCollections();
  demonstrateNullSafety();
  demonstrateAdvancedFeatures();
}

void _section(String title) => print('\n--- $title ---');

// ---------------------------------------------------------------------------
// Числа
// ---------------------------------------------------------------------------
void demonstrateNumbers() {
  _section('Числа: int, double, num');

  final int students = 25; // ціле число (64 біти)
  final double averageGrade = 87.5; // число з плаваючою комою
  num anything = 10; // num - спільний «батько» int і double
  anything = anything + 0.5; // тепер усередині double
  final inferred = 42; // тип виведено автоматично: int
  const int maxPoints = 100; // compile-time константа
  final double ratio = averageGrade / maxPoints; // final: присвоюється один раз

  print('students=$students, averageGrade=$averageGrade, anything=$anything');
  print('inferred має тип ${inferred.runtimeType}, ratio=$ratio');

  _section('Математичні операції');
  const a = 17;
  const b = 5;
  print('$a + $b = ${a + b}');
  print('$a - $b = ${a - b}');
  print('$a * $b = ${a * b}');
  print('$a / $b = ${a / b}   (звичайне ділення завжди double)');
  print('$a ~/ $b = ${a ~/ b}   (цілочисельне ділення)');
  print('$a % $b = ${a % b}   (остача)');
  print('(-7) % 3 = ${(-7) % 3}, (-7).remainder(3) = ${(-7).remainder(3)}');
  print('pow(2, 10) = ${math.pow(2, 10)}, sqrt(144) = ${math.sqrt(144)}');
  print('max(3, 9) = ${math.max(3, 9)}, min(3, 9) = ${math.min(3, 9)}');
  print('5 & 3 = ${5 & 3}, 5 | 3 = ${5 | 3}, 5 << 2 = ${5 << 2}');

  var counter = 10;
  counter++; // 11
  counter += 5; // 16
  counter ~/= 3; // 5
  print('counter після ++, +=5, ~/=3: $counter');

  print('0.1 + 0.2 = ${0.1 + 0.2}   (похибка подвійної точності!)');
  print(
    'round/floor/ceil для 7.5: ${7.5.round()}/${7.5.floor()}/${7.5.ceil()}',
  );
  print('3.14159.toStringAsFixed(2) = ${3.14159.toStringAsFixed(2)}');

  _section('Перетворення типів (type conversion)');
  final parsedInt = int.parse('42');
  final parsedDouble = double.parse('3.14');
  final bad = int.tryParse('abc'); // не кидає помилку, а повертає null
  print('int.parse("42") = $parsedInt, double.parse("3.14") = $parsedDouble');
  print('int.tryParse("abc") = $bad');
  print('3.99.toInt() = ${3.99.toInt()}, 7.toDouble() = ${7.toDouble()}');
  print(
    '255.toRadixString(2) = ${255.toRadixString(2)}, '
    '255.toRadixString(16) = ${255.toRadixString(16)}',
  );
  print(
    'num.parse("12.5") = ${num.parse('12.5')}, runtimeType: ${num.parse('12').runtimeType}',
  );
  try {
    int.parse('12x');
  } on FormatException catch (e) {
    print('int.parse("12x") кинув FormatException: ${e.message}');
  }
}

// ---------------------------------------------------------------------------
// Рядки
// ---------------------------------------------------------------------------
void demonstrateStrings() {
  _section('Рядки: операції та інтерполяція');
  const first = 'Григорій';
  const last = 'Фінічук';
  final full = '$first $last'; // string interpolation
  print('Повне ім\'я: $full, довжина: ${full.length}');
  print('Вираз у рядку: 2 + 3 = ${2 + 3}');
  print('Конкатенація: ${first + ' ' + last}');
  print('Повторення: ${'-=' * 10}');

  _section('Багаторядкові рядки та escape-послідовності');
  const multiLine = '''
Перший рядок
  Другий (з відступом)
Третій рядок''';
  print(multiLine);
  print('Табуляція:\tтак\nНовий рядок, лапка \' і \\ слеш, символ \u00A9');
  print(r'Raw-рядок не обробляє escape: C:\dart\new\table\n');

  _section('Методи String');
  const text = '  Dart — мова для мобільних застосунків  ';
  final trimmed = text.trim();
  print('trim: "$trimmed"');
  print('toUpperCase: ${trimmed.toUpperCase()}');
  print('toLowerCase: ${trimmed.toLowerCase()}');
  print('contains("мова"): ${trimmed.contains('мова')}');
  print(
    'startsWith("Dart"): ${trimmed.startsWith('Dart')}, endsWith("."): ${trimmed.endsWith('.')}',
  );
  print('indexOf("мова"): ${trimmed.indexOf('мова')}');
  print('substring(0, 4): ${trimmed.substring(0, 4)}');
  print(
    'replaceAll("мобільних", "веб"): ${trimmed.replaceAll('мобільних', 'веб')}',
  );
  print('split(" "): ${trimmed.split(' ')}');
  print(
    'padLeft(8, "."): ${'42'.padLeft(8, '.')}, padRight: ${'42'.padRight(8, '.')}|',
  );
  print('reverse: ${'Привіт'.split('').reversed.join()}');
  print(
    'codeUnitAt(0) для "A": ${'A'.codeUnitAt(0)}, runes "Дарт": ${'Дарт'.runes.toList()}',
  );
  print(
    'compareTo: ${'apple'.compareTo('banana')}  (від\'ємне: apple < banana)',
  );
  print('isEmpty: ${''.isEmpty}, isNotEmpty: ${'x'.isNotEmpty}');

  final buffer = StringBuffer(); // ефективне склеювання багатьох рядків
  for (var i = 1; i <= 5; i++) {
    buffer.write(i);
    if (i < 5) {
      buffer.write(', ');
    }
  }
  print('StringBuffer: $buffer');
}

// ---------------------------------------------------------------------------
// Булева логіка
// ---------------------------------------------------------------------------
void _logicDemo({required bool isStudent, required bool hasDebt}) {
  print('isStudent && !hasDebt = ${isStudent && !hasDebt}');
  print('isStudent || hasDebt = ${isStudent || hasDebt}');
  print('isStudent ^ hasDebt (XOR) = ${isStudent ^ hasDebt}');
}

bool _noisy(String name, bool value) {
  print('   обчислено $name -> $value');
  return value;
}

void demonstrateBooleans() {
  _section('Boolean: логіка та порівняння');
  _logicDemo(isStudent: true, hasDebt: false);

  const x = 7;
  const y = 10;
  print(
    'x == y: ${x == y}, x != y: ${x != y}, x < y: ${x < y}, x >= y: ${x >= y}',
  );
  print(
    'Діапазон 1..10: ${x >= 1 && x <= 10}, парне: ${x.isEven}, непарне: ${x.isOdd}',
  );

  print('Short-circuit (&& зупиняється на першому false):');
  final result = _noisy('A', false) && _noisy('B', true);
  print('   результат: $result (B навіть не обчислювалось)');

  _section('Умовні вирази');
  const score = 73;
  final passed = score >= 60 ? 'склав' : 'не склав'; // тернарний оператор
  print('Бал $score: $passed');

  final description = switch (score) {
    >= 90 => 'відмінно',
    >= 75 => 'добре',
    >= 60 => 'задовільно',
    _ => 'незадовільно',
  };
  print('switch expression: $description');
  print('enhanced enum: ${GradeLevel.fromScore(score.toDouble()).label}');

  if (score >= 90) {
    print('if/else: A');
  } else if (score >= 70) {
    print('if/else: B');
  } else {
    print('if/else: C або нижче');
  }

  const List<int> nothing = <int>[];
  print('Порожній список це: ${nothing.isEmpty ? 'порожній' : 'не порожній'}');
}

// ---------------------------------------------------------------------------
// Колекції
// ---------------------------------------------------------------------------
void demonstrateCollections() {
  _section('List');
  final numbers = <int>[5, 3, 8, 1];
  numbers.add(9);
  numbers.addAll([2, 7]);
  numbers.insert(0, 100);
  numbers.remove(100);
  print(
    'numbers: $numbers, length: ${numbers.length}, first: ${numbers.first}, last: ${numbers.last}',
  );
  numbers.sort();
  print('sort(): $numbers, reversed: ${numbers.reversed.toList()}');
  print(
    'contains(8): ${numbers.contains(8)}, indexOf(8): ${numbers.indexOf(8)}',
  );
  print('sublist(1, 4): ${numbers.sublist(1, 4)}');
  print('List.generate(5, i*i): ${List<int>.generate(5, (i) => i * i)}');
  print('List.filled(3, 0): ${List<int>.filled(3, 0)}');

  final more = [...numbers, 10, 11]; // spread-оператор
  final withBonus = [
    for (final n in more)
      if (n.isEven) n * 10,
  ]; // collection if + for
  print('spread: $more');
  print('collection for/if (парні x10): $withBonus');

  _section('Set (унікальні значення)');
  final withDuplicates = ['dart', 'flutter', 'dart', 'git'];
  final tags = withDuplicates.toSet(); // Set лишає тільки унікальні значення
  print('tags (дублікати зникли): $tags, length: ${tags.length}');
  print(
    'add("git") -> ${tags.add('git')} (вже був), add("sql") -> ${tags.add('sql')}',
  );
  final a = {1, 2, 3, 4};
  final b = {3, 4, 5};
  print(
    'union: ${a.union(b)}, intersection: ${a.intersection(b)}, difference: ${a.difference(b)}',
  );
  final repeated = [1, 1, 2, 2, 3];
  print('$repeated.toSet(): ${repeated.toSet()}');

  _section('Map (ключ -> значення)');
  final grades = <String, int>{'Dart': 90, 'SQL': 75};
  grades['Flutter'] = 95; // додавання
  grades.putIfAbsent('Git', () => 80); // додасть лише якщо ключа немає
  grades.update('SQL', (v) => v + 5); // зміна існуючого
  print('grades: $grades');
  print(
    'containsKey("Dart"): ${grades.containsKey('Dart')}, grades["Rust"]: ${grades['Rust']}',
  );
  print('keys: ${grades.keys.toList()}, values: ${grades.values.toList()}');
  for (final entry in grades.entries) {
    print('   ${entry.key.padRight(8)} -> ${entry.value}');
  }
  grades.remove('Git');
  grades.removeWhere((key, value) => value < 85);
  print('після remove/removeWhere(<85): $grades');
  print(
    'Map.fromIterables: ${Map<String, int>.fromIterables(['a', 'b'], [1, 2])}',
  );
  print('map(): ${grades.map((k, v) => MapEntry(k.toUpperCase(), v / 10))}');
}

// ---------------------------------------------------------------------------
// Null safety
// ---------------------------------------------------------------------------
String _loadConfig() {
  print('   (late-ініціалізація виконана саме зараз)');
  return 'config-v1';
}

/// Повертає аргумент як є; компілятор не знає наперед, null це чи ні.
String? _maybe(String? value) => value;

String greet({required String name, String? title}) =>
    title == null ? 'Вітаю, $name!' : 'Вітаю, $title $name!';

void demonstrateNullSafety() {
  _section('Nullable-типи та null-оператори');
  const String nonNullable = 'завжди є значення'; // null присвоїти не можна
  String? nickname = _maybe(null); // тип зі знаком ? може бути null
  print('nonNullable: $nonNullable, nickname: $nickname');

  print('nickname?.length (безпечний виклик): ${nickname?.length}');
  print(
    'nickname ?? "немає" (значення за замовчуванням): ${nickname ?? 'немає'}',
  );
  nickname ??= 'Гриць'; // присвоїти, лише якщо зараз null
  print('після ??=: $nickname');
  String? city = _maybe('Київ');
  city ??= 'Львів'; // city вже має значення - нічого не змінює
  print('city ??= "Львів" залишив: $city');

  final int? parsed = int.tryParse('12');
  if (parsed != null) {
    // тут parsed автоматично «промоутиться» до int
    print('type promotion: parsed.isEven = ${parsed.isEven}');
  }
  if (int.tryParse('99') case final value?) {
    print('null-check pattern (Dart 3): value = $value');
  }

  final List<int>? maybeList = null;
  print(
    'maybeList?[0]: ${maybeList?[0]}, maybeList?.length ?? 0: ${maybeList?.length ?? 0}',
  );
  final Map<String, String>? settings = {'lang': 'uk'};
  print('settings?["lang"]: ${settings?['lang']}');

  final String? mustExist = _maybe(null);
  try {
    print(mustExist!.length); // оператор ! стверджує "тут точно не null"
  } catch (e) {
    print('mustExist! кинув помилку: $e');
  }

  _section('late та required');
  late String deferred; // буде ініціалізовано пізніше, до першого читання
  deferred = 'ініціалізовано пізніше';
  print('late: $deferred');
  late final String lazy = _loadConfig(); // ліниве обчислення
  print('late final оголошено, але ще не обчислено');
  print('lazy = $lazy');
  print('lazy вдруге (без повторного обчислення) = $lazy');

  print(greet(name: 'Олено'));
  print(greet(name: 'Петренко', title: 'пане'));
  // greet(); // помилка компіляції: required-параметр name не передано
}

// ---------------------------------------------------------------------------
// Сучасні можливості Dart 3 (records, patterns, sealed, extension, mixin)
// ---------------------------------------------------------------------------
sealed class Shape {
  const Shape();
}

class Circle extends Shape {
  const Circle(this.radius);
  final double radius;
}

class Rectangle extends Shape {
  const Rectangle(this.width, this.height);
  final double width;
  final double height;
}

/// switch по sealed-класу має бути вичерпним - компілятор це перевіряє.
double area(Shape shape) => switch (shape) {
  Circle(:final radius) => math.pi * radius * radius,
  Rectangle(:final width, :final height) => width * height,
};

extension StringCapitalize on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

mixin Logger {
  void log(String message) => print('   [LOG] $message');
}

class Service with Logger {
  void run() => log('сервіс запущено');
}

T firstOr<T>(List<T> items, T fallback) =>
    items.isEmpty ? fallback : items.first;

(int, int) minMax(List<int> values) =>
    (values.reduce(math.min), values.reduce(math.max));

void demonstrateAdvancedFeatures() {
  _section('Records та destructuring');
  final (lo, hi) = minMax([4, 9, 1, 7]);
  print('minMax([4,9,1,7]) -> min=$lo, max=$hi');
  final person = (name: 'Ліна', age: 20); // record з іменованими полями
  print('record: ${person.name}, ${person.age}');

  _section('Pattern matching + sealed class');
  print('area(Circle(2)) = ${area(const Circle(2)).toStringAsFixed(2)}');
  print('area(Rectangle(3, 4)) = ${area(const Rectangle(3, 4))}');

  _section('Extension, mixin, generics, cascade');
  print('"dart".capitalize() = ${'dart'.capitalize()}');
  Service().run();
  print(
    'firstOr<int>([], -1) = ${firstOr<int>([], -1)}, firstOr(["a"], "z") = ${firstOr(['a'], 'z')}',
  );
  final list = <int>[]
    ..add(1)
    ..add(2)
    ..addAll([3, 4]); // cascade: кілька викликів на одному об'єкті
  print('cascade: $list');
}
