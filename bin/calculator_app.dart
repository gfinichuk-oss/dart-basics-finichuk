// bin/calculator_app.dart
// Консольний калькулятор (deliverable 2.3, Task 1).
//
// Запуск:
//   dart run bin/calculator_app.dart                    - демонстраційні вирази
//   dart run bin/calculator_app.dart "2 + 3 * (4 - 1)"  - один вираз
//   dart run bin/calculator_app.dart -i                 - інтерактивний режим
import 'dart:io';

import 'package:dart_basics_finichuk/utils/calculator.dart';

const List<String> _demoExpressions = <String>[
  '2 + 3 * 4',
  '(2 + 3) * 4',
  '10 / 4',
  '17 % 5',
  '2 ^ 10',
  '-2 ^ 2',
  '2 ^ -1',
  'sqrt(144) + abs(-5)',
  '100 - 15 * (3 + 2) / 5',
  '1 / 0',
  '2 + * 3',
  '(1 + 2',
  'foo(3)',
];

String _calculate(String expression) {
  try {
    return Calculator.format(Calculator.evaluate(expression));
  } on CalculatorException catch (e) {
    return 'ПОМИЛКА: ${e.message}';
  }
}

void main(List<String> arguments) {
  print('=== Консольний калькулятор ===');

  if (arguments.contains('-i')) {
    print(
      'Введіть вираз (порожній рядок або "exit" - вихід). Підтримка: + - * / % ^ ( ) sqrt() abs()',
    );
    while (true) {
      stdout.write('> ');
      final line = stdin.readLineSync();
      if (line == null || line.trim().isEmpty || line.trim() == 'exit') {
        break;
      }
      print('= ${_calculate(line)}');
    }
    print('До побачення!');
    return;
  }

  final expressions = arguments.isEmpty ? _demoExpressions : arguments;
  for (final expression in expressions) {
    print('${expression.padRight(26)} = ${_calculate(expression)}');
  }

  print('\nБазові операції:');
  print('add(2, 3) = ${Calculator.format(Calculator.add(2, 3))}');
  print('divide(7, 2) = ${Calculator.format(Calculator.divide(7, 2))}');
  print(
    'percentOf(15, 200) = ${Calculator.format(Calculator.percentOf(15, 200))}',
  );
  print('squareRoot(2) = ${Calculator.format(Calculator.squareRoot(2))}');
}
