import 'data_processor.dart';

/// Результат аналізу тексту (незмінний об'єкт).
class TextAnalysis {
  const TextAnalysis({
    required this.characters,
    required this.charactersNoSpaces,
    required this.words,
    required this.uniqueWords,
    required this.sentences,
    required this.lines,
    required this.vowels,
    required this.averageWordLength,
    required this.longestWord,
    required this.topWords,
  });

  final int characters;
  final int charactersNoSpaces;
  final int words;
  final int uniqueWords;
  final int sentences;
  final int lines;
  final int vowels;
  final double averageWordLength;
  final String longestWord;
  final List<MapEntry<String, int>> topWords;

  /// Текстовий звіт для консолі.
  String toReport() {
    final buffer = StringBuffer()
      ..writeln('Символів (всього):        $characters')
      ..writeln('Символів (без пробілів):  $charactersNoSpaces')
      ..writeln('Слів:                     $words')
      ..writeln('Унікальних слів:          $uniqueWords')
      ..writeln('Речень:                   $sentences')
      ..writeln('Рядків:                   $lines')
      ..writeln('Голосних літер:           $vowels')
      ..writeln(
        'Середня довжина слова:    ${averageWordLength.toStringAsFixed(2)}',
      )
      ..writeln('Найдовше слово:           $longestWord')
      ..writeln('Топ слів:');
    for (final entry in topWords) {
      buffer.writeln('  ${entry.key.padRight(14)} ${entry.value}');
    }
    return buffer.toString().trimRight();
  }
}

const String _vowels = 'аеєиіїоуюяaeiouy';

/// Аналізує [text]: підрахунок слів, символів, речень, частот слів.
TextAnalysis analyzeText(String text, {int top = 5}) {
  final frequencies = DataProcessor.countWords(text);
  final totalWords = frequencies.values.fold<int>(
    0,
    (sum, count) => sum + count,
  );

  // Усі слова з повторами - для середньої довжини.
  final lengthSum = frequencies.entries.fold<int>(
    0,
    (sum, e) => sum + e.key.runes.length * e.value,
  );

  var longest = '';
  for (final word in frequencies.keys) {
    if (word.runes.length > longest.runes.length) {
      longest = word;
    }
  }

  final ranked = frequencies.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });

  final sentences = text
      .split(RegExp(r'[.!?…]+'))
      .where((part) => part.trim().isNotEmpty)
      .length;

  final vowelCount = text
      .toLowerCase()
      .runes
      .where((r) => _vowels.contains(String.fromCharCode(r)))
      .length;

  return TextAnalysis(
    characters: text.runes.length,
    charactersNoSpaces: text.replaceAll(RegExp(r'\s'), '').runes.length,
    words: totalWords,
    uniqueWords: frequencies.length,
    sentences: sentences,
    lines: text.isEmpty ? 0 : text.split('\n').length,
    vowels: vowelCount,
    averageWordLength: totalWords == 0 ? 0 : lengthSum / totalWords,
    longestWord: longest,
    topWords: ranked.take(top).toList(),
  );
}
