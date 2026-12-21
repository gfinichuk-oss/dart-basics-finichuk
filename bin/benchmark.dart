// bin/benchmark.dart
// Performance benchmarks (DEL-5): порівняння реалізацій однієї задачі.
//
// Запуск: dart run bin/benchmark.dart
import 'package:dart_basics_finichuk/utils/calculator.dart';

/// Fibonacci з мемоізацією (кеш у Map).
int fibonacciMemo(int n, [Map<int, int>? cache]) {
  final memo = cache ?? <int, int>{};
  if (n < 2) {
    return n;
  }
  return memo[n] ??= fibonacciMemo(n - 1, memo) + fibonacciMemo(n - 2, memo);
}

int _time(String label, int Function() action, {int repeat = 1}) {
  late int result;
  final stopwatch = Stopwatch()..start();
  for (var i = 0; i < repeat; i++) {
    result = action();
  }
  stopwatch.stop();
  print(
    '  ${label.padRight(34)} ${stopwatch.elapsedMicroseconds.toString().padLeft(9)} мкс   (результат: $result)',
  );
  return stopwatch.elapsedMicroseconds;
}

void main() {
  print('=== Performance benchmarks ===');

  print('\nFibonacci(32): рекурсія vs ітерація vs мемоізація');
  final naive = _time('рекурсивний fibonacci(32)', () => fibonacci(32));
  final iterative = _time(
    'ітеративний (×1000 повторів)',
    () => fibonacciIterative(32),
    repeat: 1000,
  );
  final memo = _time(
    'мемоізація (×1000 повторів)',
    () => fibonacciMemo(32),
    repeat: 1000,
  );
  print(
    '  -> рекурсія повільніша за один виклик ітерації приблизно у ${(naive / (iterative / 1000)).round()} разів',
  );
  print(
    '  -> один виклик мемоізації: ~${(memo / 1000).toStringAsFixed(1)} мкс',
  );

  print('\nСума 1..1 000 000: цикл vs fold vs reduce');
  final data = List<int>.generate(1000000, (i) => i + 1);
  _time('for-цикл', () {
    var sum = 0;
    for (final n in data) {
      sum += n;
    }
    return sum;
  });
  _time('fold', () => data.fold<int>(0, (a, b) => a + b));
  _time('reduce', () => data.reduce((a, b) => a + b));

  print('\nСклеювання 20 000 рядків: оператор + vs StringBuffer');
  _time('s += "x" у циклі', () {
    var s = '';
    for (var i = 0; i < 20000; i++) {
      s += 'x';
    }
    return s.length;
  });
  _time('StringBuffer.write', () {
    final buffer = StringBuffer();
    for (var i = 0; i < 20000; i++) {
      buffer.write('x');
    }
    return buffer.length;
  });

  print(
    '\nПошук у 100 000 елементах: List.contains vs Set.contains (1000 пошуків)',
  );
  final list = List<int>.generate(100000, (i) => i);
  final set = list.toSet();
  _time('List.contains', () {
    var found = 0;
    for (var i = 0; i < 1000; i++) {
      if (list.contains(99999 - i)) {
        found++;
      }
    }
    return found;
  });
  _time('Set.contains', () {
    var found = 0;
    for (var i = 0; i < 1000; i++) {
      if (set.contains(99999 - i)) {
        found++;
      }
    }
    return found;
  });
}
