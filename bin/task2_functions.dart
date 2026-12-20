// bin/task2_functions.dart
// Завдання 2.2: функції в Dart - звичайні, з optional/named параметрами,
// анонімні, closures, higher-order, рекурсивні.
//
// Самі utility-функції (calculateSum, calculateAverage, formatName, fibonacci,
// factorial) лежать у lib/utils/calculator.dart, щоб їх можна було тестувати.
//
// Запуск: dart run bin/task2_functions.dart
import 'package:dart_basics_finichuk/utils/calculator.dart';

void main() {
  print('=== Dart Functions Demo ===');

  testBasicFunctions();
  testAdvancedFunctions();
  testFunctionalProgramming();
  testRecursiveFunctions();
}

void _section(String title) => print('\n--- $title ---');

// 1. Звичайні функції з різними параметрами
void testBasicFunctions() {
  _section('1. Звичайні функції');
  print('calculateSum(7, 5) = ${calculateSum(7, 5)}');
  print(
    'calculateAverage([80, 90.5, 70]) = ${calculateAverage([80, 90.5, 70]).toStringAsFixed(2)}',
  );
  try {
    calculateAverage([]);
  } on ArgumentError catch (e) {
    print('calculateAverage([]) -> ArgumentError: ${e.message}');
  }
}

// 2. Optional, named, default параметри, arrow-синтаксис
String describeStudent(String name, [int? age, String city = 'Київ']) =>
    age == null ? '$name ($city)' : '$name, $age р. ($city)';

double area({required double width, required double height}) => width * height;

void testAdvancedFunctions() {
  _section('2. Optional / named / default параметри');
  print(formatName('Григорій', 'Фінічук'));
  print(formatName('Григорій', 'Фінічук', middleName: 'Леонідович'));
  print(formatName('Григорій', 'Фінічук', uppercase: true));
  print(
    formatName('Іван', 'Петренко', uppercase: true, middleName: 'Олегович'),
  );

  print(describeStudent('Олена'));
  print(describeStudent('Олена', 19));
  print(describeStudent('Олена', 19, 'Львів'));
  print('area(width: 3, height: 4.5) = ${area(width: 3, height: 4.5)}');

  _section('2b. Функція як значення (typedef, tear-off, higher-order)');
  final operations = <String, double Function(double, double)>{
    'додати': (a, b) => a + b,
    'відняти': (a, b) => a - b,
    'помножити': (a, b) => a * b,
    'розділити': Calculator.divide, // tear-off: передаємо метод без виклику
  };
  operations.forEach((name, fn) => print('  10 $name 4 = ${fn(10, 4)}'));

  int applyTwice(int Function(int) f, int x) => f(f(x));
  print('applyTwice(x -> x * 3, 2) = ${applyTwice((x) => x * 3, 2)}');
}

// 3. Anonymous functions, closures, map/where/fold
void testFunctionalProgramming() {
  _section('3. Анонімні функції: map / where / fold / reduce');
  final numbers = <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
  final squares = numbers.map((n) => n * n).toList();
  final evens = numbers.where((n) => n.isEven).toList();
  final sum = numbers.fold<int>(0, (acc, n) => acc + n);
  final product = numbers.take(5).reduce((a, b) => a * b);
  print('numbers:  $numbers');
  print('map (n*n): $squares');
  print('where (парні): $evens');
  print('fold (сума): $sum, reduce (добуток перших 5): $product');
  print(
    'any(>9): ${numbers.any((n) => n > 9)}, every(>0): ${numbers.every((n) => n > 0)}',
  );

  final names = ['анна', 'богдан', 'віра'];
  print(
    'Імена з великої: ${names.map((n) => '${n[0].toUpperCase()}${n.substring(1)}').toList()}',
  );

  _section('3b. Closures та scope');
  // Closure «запам'ятовує» змінну count з навколишньої області видимості.
  int Function() makeCounter() {
    var count = 0;
    return () => ++count;
  }

  final counterA = makeCounter();
  final counterB = makeCounter();
  print('counterA: ${counterA()}, ${counterA()}, ${counterA()}');
  print('counterB (незалежний): ${counterB()}');

  // Фабрика функцій: множник запам'ятовується в closure.
  double Function(double) multiplier(double factor) =>
      (x) => x * factor;
  final double2 = multiplier(2);
  final vat = multiplier(1.2);
  print(
    'multiplier(2)(21) = ${double2(21)}, multiplier(1.2)(100) = ${vat(100).toStringAsFixed(1)}',
  );

  var outer = 'зовнішня';
  void show() {
    final inner = 'внутрішня'; // видима лише всередині show()
    print('Scope: $outer + $inner');
  }

  show();
  outer = 'змінена'; // closure бачить актуальне значення
  show();

  // Композиція функцій.
  String Function(String) compose(
    String Function(String) f,
    String Function(String) g,
  ) =>
      (s) => g(f(s));
  final shout = compose((s) => s.trim(), (s) => '${s.toUpperCase()}!');
  print('compose(trim, upper+!)("  привіт ") = ${shout('  привіт ')}');
}

// 4. Рекурсія
void testRecursiveFunctions() {
  _section('4. Рекурсивні функції');
  final fib = List<int>.generate(12, fibonacci);
  print('fibonacci(0..11) = $fib');
  print('fibonacci(30) = ${fibonacci(30)}');
  print(
    'factorial(5) = ${factorial(5)}, factorial(10) = ${factorial(10)}, factorial(20) = ${factorial(20)}',
  );
  try {
    factorial(25);
  } on RangeError catch (e) {
    print('factorial(25) -> RangeError: ${e.message}');
  }
  try {
    fibonacci(-1);
  } on ArgumentError catch (e) {
    print('fibonacci(-1) -> ArgumentError: ${e.message}');
  }
}
