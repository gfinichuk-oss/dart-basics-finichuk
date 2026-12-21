// bin/text_analyzer_app.dart
// Текстовий аналізатор (deliverable 2.3, Task 2): підрахунок слів, символів, речень.
//
// Запуск:
//   dart run bin/text_analyzer_app.dart              - аналіз вбудованого тексту
//   dart run bin/text_analyzer_app.dart file.txt     - аналіз файлу
import 'dart:io';

import 'package:dart_basics_finichuk/utils/text_analyzer.dart';

const String _sampleText = '''
Dart - це мова програмування від Google. Вона оптимізована для швидких застосунків на будь-якій платформі!
Flutter використовує Dart для мобільних, веб і десктопних застосунків. Чи легко вивчити Dart? Так, якщо практикуватися щодня.
Dart має null safety, а Dart-код компілюється в нативний код.''';

void main(List<String> arguments) {
  print('=== Текстовий аналізатор ===');

  String text;
  if (arguments.isEmpty) {
    print('Файл не вказано, аналізую вбудований текст:\n');
    text = _sampleText;
  } else {
    final file = File(arguments.first);
    if (!file.existsSync()) {
      print('Файл "${arguments.first}" не знайдено.');
      exitCode = 1;
      return;
    }
    text = file.readAsStringSync();
  }

  print(analyzeText(text, top: 6).toReport());
}
