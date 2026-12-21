// bin/task5_async.dart
// Завдання 5: асинхронне програмування - Future, Stream, async/await, file I/O.
//
// Запуск: dart run bin/task5_async.dart
// Результати файлових операцій: output/students.json, output/async_results.json
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_basics_finichuk/models/student.dart';
import 'package:dart_basics_finichuk/utils/csv_loader.dart';
import 'package:dart_basics_finichuk/utils/paths.dart';

Future<void> main() async {
  print('=== Dart Async Programming Demo ===');

  await demonstrateFutures();
  await demonstrateStreams();
  await demonstrateFileOperations();
}

void _section(String title) => print('\n--- $title ---');

/// «База» для імітації API.
final Map<String, String> _fakeApi = <String, String>{
  'S001': '{"id":"S001","name":"Олена Коваленко"}',
  'S002': '{"id":"S002","name":"Максим Шевченко"}',
  'S003': '{"id":"S003","name":"Софія Бондаренко"}',
  'S004': '{"id":"S004","name":"Андрій Мельник"}',
};

/// Імітація API-запиту: чекає 1 секунду і повертає JSON-рядок.
Future<String> fetchStudentData(String studentId) async {
  await Future<void>.delayed(const Duration(seconds: 1));
  final data = _fakeApi[studentId];
  if (data == null) {
    throw StateError('Студента $studentId не знайдено (404)');
  }
  return data;
}

/// Читає JSON-масив студентів з файлу.
Future<List<Student>> loadStudentsFromFile(String filename) async {
  final content = await File(filename).readAsString();
  final decoded = jsonDecode(content) as List<dynamic>;
  return decoded
      .map((item) => Student.fromJson(item as Map<String, dynamic>))
      .toList();
}

/// Записує студентів у файл як JSON (з відступами).
Future<void> saveStudentsToFile(List<Student> students, String filename) async {
  final file = File(filename);
  await file.parent.create(recursive: true);
  const encoder = JsonEncoder.withIndent('  ');
  await file.writeAsString(
    encoder.convert(students.map((s) => s.toJson()).toList()),
  );
}

/// Stream студентів: кожні 150 мс «приходить» наступний (async* + yield).
Stream<Student> studentStream(List<Student> source) async* {
  for (final student in source) {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    yield student;
  }
}

// ---------------------------------------------------------------------------
// Futures
// ---------------------------------------------------------------------------
Future<void> demonstrateFutures() async {
  _section('Future + async/await');
  final stopwatch = Stopwatch()..start();
  final one = await fetchStudentData('S001');
  print('Отримано за ${stopwatch.elapsedMilliseconds} мс: $one');

  _section('Послідовно (await по черзі) vs паралельно (Future.wait)');
  final ids = <String>['S001', 'S002', 'S003', 'S004'];

  stopwatch
    ..reset()
    ..start();
  final sequential = <String>[];
  for (final id in ids) {
    sequential.add(await fetchStudentData(id));
  }
  final sequentialMs = stopwatch.elapsedMilliseconds;
  print('Послідовно: ${sequential.length} запити за $sequentialMs мс');

  stopwatch
    ..reset()
    ..start();
  final parallel = await Future.wait(ids.map(fetchStudentData));
  final parallelMs = stopwatch.elapsedMilliseconds;
  print(
    'Паралельно (Future.wait): ${parallel.length} запити за $parallelMs мс',
  );
  print('Прискорення: ×${(sequentialMs / parallelMs).toStringAsFixed(1)}');

  _section('Обробка помилок');
  try {
    await fetchStudentData('S999');
  } on StateError catch (e) {
    print('try/catch: ${e.message}');
  }

  final recovered = await fetchStudentData('S999')
      .catchError((Object e) => '{"id":"?","name":"невідомий"}');
  print('catchError зі значенням за замовчуванням: $recovered');

  final withFinally = StringBuffer();
  try {
    await fetchStudentData('S999');
  } catch (_) {
    withFinally.write('помилка; ');
  } finally {
    withFinally.write('finally виконується завжди');
  }
  print('finally: $withFinally');

  final mixed = await Future.wait(<Future<String>>[
    fetchStudentData('S001'),
    fetchStudentData('S404').catchError((Object _) => 'fallback'),
  ]);
  print(
    'Future.wait з catchError всередині: ${mixed.length} результати (другий = ${mixed[1]})',
  );

  _section('Timeout');
  try {
    await fetchStudentData('S001').timeout(const Duration(milliseconds: 300));
  } on TimeoutException catch (e) {
    print(
      'timeout(300 мс) спрацював: TimeoutException після ${e.duration?.inMilliseconds} мс',
    );
  }

  _section('Порядок виконання: microtask / event queue');
  final order = <String>[];
  final done = Completer<void>();
  Timer.run(() {
    order.add('3 event (Timer.run)');
    done.complete();
  });
  scheduleMicrotask(() => order.add('2 microtask'));
  order.add('1 синхронний код');
  await done.future;
  print(order.join('  ->  '));
}

// ---------------------------------------------------------------------------
// Streams
// ---------------------------------------------------------------------------
Future<void> demonstrateStreams() async {
  _section('Streams: listen, transform, await for');
  final students = loadStudentsFromCsvFile(projectPath('data/students.csv'));

  print('listen():');
  final received = <String>[];
  final subscription = studentStream(students.take(3).toList())
      .listen((student) => received.add(student.lastName));
  // asFuture завершується, коли stream закрито (onDone/onError він бере на себе).
  await subscription.asFuture<void>();
  print('  stream завершився, отримано: $received');

  print('transform: where + map + take:');
  final topNames = await studentStream(students)
      .where((s) => s.gpa >= 80)
      .map((s) => '${s.fullName} (${s.gpa.toStringAsFixed(1)})')
      .take(3)
      .toList();
  topNames.forEach((name) => print('  $name'));

  print('await for + агрегація:');
  var count = 0;
  var total = 0.0;
  await for (final student in studentStream(students)) {
    count++;
    total += student.gpa;
  }
  print(
    '  опрацьовано $count студентів, середній GPA = ${(total / count).toStringAsFixed(2)}',
  );

  print('broadcast stream (кілька слухачів) + StreamController:');
  final controller = StreamController<int>.broadcast();
  final sumFuture = controller.stream.fold<int>(0, (a, b) => a + b);
  final evensFuture = controller.stream.where((n) => n.isEven).toList();
  for (var i = 1; i <= 6; i++) {
    controller.add(i);
  }
  await controller.close();
  print('  сума = ${await sumFuture}, парні = ${await evensFuture}');
}

// ---------------------------------------------------------------------------
// File I/O + порівняння продуктивності
// ---------------------------------------------------------------------------
Future<void> demonstrateFileOperations() async {
  _section('File I/O: Read (CSV) -> Process -> Write (JSON)');
  final students = loadStudentsFromCsvFile(projectPath('data/students.csv'));
  print('Read:    прочитано ${students.length} студентів з data/students.csv');

  final processed = students.where((s) => s.gpa >= 60).toList()
    ..sort((a, b) => b.gpa.compareTo(a.gpa));
  print(
    'Process: ${processed.length} студентів з GPA >= 60 (відсортовано за GPA)',
  );

  final jsonPath = projectPath('output/students.json');
  await saveStudentsToFile(processed, jsonPath);
  print(
    'Write:   збережено output/students.json (${await File(jsonPath).length()} байт)',
  );

  final reloaded = await loadStudentsFromFile(jsonPath);
  final same =
      reloaded.length == processed.length &&
      List<bool>.generate(
        reloaded.length,
        (i) =>
            reloaded[i].id == processed[i].id &&
            reloaded[i].gpa == processed[i].gpa,
      ).every((ok) => ok);
  print(
    'Перевірка round-trip (save -> load): ${same ? 'дані збігаються' : 'ДАНІ РОЗІЙШЛИСЬ'}',
  );

  _section('Обробка помилок файлових операцій');
  try {
    await loadStudentsFromFile(projectPath('output/nope.json'));
  } on FileSystemException catch (e) {
    print('Файл не існує -> FileSystemException: ${e.message}');
  }
  final broken = File(projectPath('output/broken.json'));
  await broken.writeAsString('{ це не json');
  try {
    await loadStudentsFromFile(broken.path);
  } on FormatException catch (e) {
    print('Пошкоджений JSON -> FormatException: ${e.message}');
  } finally {
    await broken.delete();
  }

  _section('Performance comparison: sync vs async I/O, 2000 студентів');
  final many = <Student>[
    for (var i = 0; i < 2000; i++) students[i % students.length],
  ];
  final bigPath = projectPath('output/big_students.json');

  final syncWatch = Stopwatch()..start();
  File(bigPath)
      .writeAsStringSync(jsonEncode(many.map((s) => s.toJson()).toList()));
  final syncBack =
      (jsonDecode(File(bigPath).readAsStringSync()) as List<dynamic>).length;
  syncWatch.stop();

  final asyncWatch = Stopwatch()..start();
  await saveStudentsToFile(many, bigPath);
  final asyncBack = (await loadStudentsFromFile(bigPath)).length;
  asyncWatch.stop();

  print(
    'sync  write+read: ${syncWatch.elapsedMilliseconds} мс ($syncBack записів)',
  );
  print(
    'async write+read: ${asyncWatch.elapsedMilliseconds} мс ($asyncBack записів)',
  );
  print(
    'Висновок: для одного файлу різниця мала; async виграє, коли поки йде I/O,'
    ' програма виконує інші задачі (UI, мережа), а не блокується.',
  );

  await File(bigPath).delete();

  final summary = <String, Object>{
    'studentsRead': students.length,
    'studentsSaved': processed.length,
    'syncMs': syncWatch.elapsedMilliseconds,
    'asyncMs': asyncWatch.elapsedMilliseconds,
  };
  await File(projectPath('output/async_results.json'))
      .writeAsString(const JsonEncoder.withIndent('  ').convert(summary));
  print('\nПідсумок збережено: output/async_results.json');
}
