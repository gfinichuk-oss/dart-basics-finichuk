import 'dart:math' as math;

/// Помилка калькулятора (ділення на нуль, неправильний вираз тощо).
class CalculatorException implements Exception {
  CalculatorException(this.message);

  final String message;

  @override
  String toString() => 'CalculatorException: $message';
}

/// Калькулятор: базові операції + обчислення виразів з пріоритетами та дужками.
class Calculator {
  const Calculator._();

  static double add(num a, num b) => (a + b).toDouble();

  static double subtract(num a, num b) => (a - b).toDouble();

  static double multiply(num a, num b) => (a * b).toDouble();

  static double divide(num a, num b) {
    if (b == 0) {
      throw CalculatorException('Ділення на нуль');
    }
    return a / b;
  }

  static double modulo(num a, num b) {
    if (b == 0) {
      throw CalculatorException('Остача від ділення на нуль');
    }
    return (a % b).toDouble();
  }

  static double power(num base, num exponent) =>
      math.pow(base, exponent).toDouble();

  static double squareRoot(num value) {
    if (value < 0) {
      throw CalculatorException('Квадратний корінь з від\'ємного числа');
    }
    return math.sqrt(value);
  }

  /// [percent]% від [value]: `percentOf(15, 200) == 30`.
  static double percentOf(num percent, num value) => value * percent / 100;

  /// Обчислює вираз: `+ - * / % ^`, дужки, унарний мінус, `sqrt(x)`, `abs(x)`.
  static double evaluate(String expression) => _Parser(expression).parse();

  /// Гарно друкує результат: `7.0 -> "7"`, `0.5 -> "0.5"`.
  static String format(double value) {
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    final text = value.toStringAsFixed(10);
    return text
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}

/// Рекурсивний низхідний парсер:
///
/// ```
/// expression := term (('+' | '-') term)*
/// term       := unary (('*' | '/' | '%') unary)*
/// unary      := ('-' | '+') unary | power
/// power      := primary ('^' unary)?
/// primary    := number | '(' expression ')' | name '(' expression ')'
/// ```
class _Parser {
  _Parser(this._source);

  final String _source;
  int _pos = 0;

  double parse() {
    if (_source.trim().isEmpty) {
      throw CalculatorException('Порожній вираз');
    }
    final value = _expression();
    _skipSpaces();
    if (_pos < _source.length) {
      throw CalculatorException(
        'Неочікуваний символ "${_source[_pos]}" на позиції ${_pos + 1}',
      );
    }
    return value;
  }

  void _skipSpaces() {
    while (_pos < _source.length && _source[_pos].trim().isEmpty) {
      _pos++;
    }
  }

  bool _match(String char) {
    _skipSpaces();
    if (_pos < _source.length && _source[_pos] == char) {
      _pos++;
      return true;
    }
    return false;
  }

  double _expression() {
    var value = _term();
    while (true) {
      if (_match('+')) {
        value = Calculator.add(value, _term());
      } else if (_match('-')) {
        value = Calculator.subtract(value, _term());
      } else {
        return value;
      }
    }
  }

  double _term() {
    var value = _unary();
    while (true) {
      if (_match('*')) {
        value = Calculator.multiply(value, _unary());
      } else if (_match('/')) {
        value = Calculator.divide(value, _unary());
      } else if (_match('%')) {
        value = Calculator.modulo(value, _unary());
      } else {
        return value;
      }
    }
  }

  double _unary() {
    if (_match('-')) {
      return -_unary();
    }
    if (_match('+')) {
      return _unary();
    }
    return _power();
  }

  double _power() {
    final base = _primary();
    if (_match('^')) {
      return Calculator.power(base, _unary());
    }
    return base;
  }

  double _primary() {
    _skipSpaces();
    if (_pos >= _source.length) {
      throw CalculatorException('Вираз обірвано: очікувалось число');
    }
    if (_match('(')) {
      final value = _expression();
      if (!_match(')')) {
        throw CalculatorException('Відсутня закриваюча дужка');
      }
      return value;
    }

    final code = _source.codeUnitAt(_pos);
    if (_isLetter(code)) {
      return _function();
    }
    return _number();
  }

  double _function() {
    final start = _pos;
    while (_pos < _source.length && _isLetter(_source.codeUnitAt(_pos))) {
      _pos++;
    }
    final name = _source.substring(start, _pos);
    if (!_match('(')) {
      throw CalculatorException('Після "$name" очікувалась "("');
    }
    final argument = _expression();
    if (!_match(')')) {
      throw CalculatorException('Відсутня закриваюча дужка у $name(...)');
    }
    switch (name) {
      case 'sqrt':
        return Calculator.squareRoot(argument);
      case 'abs':
        return argument.abs();
      default:
        throw CalculatorException('Невідома функція "$name"');
    }
  }

  double _number() {
    final start = _pos;
    while (_pos < _source.length &&
        (_isDigit(_source.codeUnitAt(_pos)) || _source[_pos] == '.')) {
      _pos++;
    }
    final text = _source.substring(start, _pos);
    final value = double.tryParse(text);
    if (text.isEmpty || value == null) {
      throw CalculatorException(
        'Очікувалось число на позиції ${start + 1}, знайдено "${_source[start]}"',
      );
    }
    return value;
  }

  bool _isDigit(int code) => code >= 0x30 && code <= 0x39;

  bool _isLetter(int code) =>
      (code >= 0x61 && code <= 0x7A) || (code >= 0x41 && code <= 0x5A);
}

// ---------------------------------------------------------------------------
// Utility-функції з практичної (завдання 2.2). Живуть у lib/, щоб їх можна було
// і запускати з bin/task2_functions.dart, і покривати тестами.
// ---------------------------------------------------------------------------

/// Сума двох цілих.
int calculateSum(int a, int b) => a + b;

/// Середнє арифметичне списку. Порожній список - помилка.
double calculateAverage(List<double> numbers) {
  if (numbers.isEmpty) {
    throw ArgumentError.value(
      numbers,
      'numbers',
      'Список не може бути порожнім',
    );
  }
  return numbers.reduce((a, b) => a + b) / numbers.length;
}

/// Форматує ім'я: обов'язкові positional-параметри, необов'язкові named.
///
/// `formatName('Іван', 'Петренко', middleName: 'Олегович')` -> `Іван Олегович Петренко`.
String formatName(
  String firstName,
  String lastName, {
  String? middleName,
  bool uppercase = false,
}) {
  final parts = <String>[
    firstName,
    if (middleName != null && middleName.isNotEmpty) middleName,
    lastName,
  ];
  final result = parts.join(' ');
  return uppercase ? result.toUpperCase() : result;
}

/// Число Фібоначчі (рекурсивно): fib(0)=0, fib(1)=1.
int fibonacci(int n) {
  if (n < 0) {
    throw ArgumentError.value(n, 'n', 'Має бути невід\'ємним');
  }
  if (n < 2) {
    return n;
  }
  return fibonacci(n - 1) + fibonacci(n - 2);
}

/// Число Фібоначчі ітеративно (швидка версія для порівняння в benchmark).
int fibonacciIterative(int n) {
  if (n < 0) {
    throw ArgumentError.value(n, 'n', 'Має бути невід\'ємним');
  }
  var previous = 0;
  var current = 1;
  for (var i = 0; i < n; i++) {
    final next = previous + current;
    previous = current;
    current = next;
  }
  return previous;
}

/// Факторіал (рекурсивно). Для n > 20 результат не вміщується в 64-бітний int.
int factorial(int n) {
  if (n < 0) {
    throw ArgumentError.value(n, 'n', 'Має бути невід\'ємним');
  }
  if (n > 20) {
    throw RangeError.range(
      n,
      0,
      20,
      'n',
      'Для n > 20 результат переповнює int',
    );
  }
  return n <= 1 ? 1 : n * factorial(n - 1);
}
