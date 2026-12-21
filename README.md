# dart-basics-finichuk

Практична робота 4 «Основи мови Dart» з дисципліни «Програмування для мобільних платформ».

- **Виконавець:** Григорій Фінічук, група АЛК-43
- **Заклад:** Фаховий коледж ЗВО «Міжнародний науково-технічний університет імені академіка Юрія Бугая»
- **Dart SDK:** 3.8.0 або новіша (код перевірявся на Dart 3.14.4)

## Що в проєкті

Набір консольних програм на Dart, що охоплюють п'ять завдань практичної:

| Завдання | Файл | Що демонструє |
|---|---|---|
| 1. Налаштування проєкту | `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, ця документація | структура `bin/`, `lib/`, `test/`, lints |
| 2.1 Змінні та типи | `bin/task1_variables.dart` | int/double/num, String, bool, List/Set/Map, null safety, records, sealed, extension, mixin |
| 2.2 Функції | `bin/task2_functions.dart` + `lib/utils/calculator.dart` | optional/named параметри, closures, map/where/fold, рекурсія |
| 2.3 Консольні застосунки | `bin/calculator_app.dart`, `bin/text_analyzer_app.dart` | калькулятор виразів і текстовий аналізатор |
| 3. ООП | `bin/task3_classes.dart` + `lib/models/` | класи, наслідування, поліморфізм, інкапсуляція, CRUD |
| 4. Колекції | `bin/task4_collections.dart` + `lib/utils/data_processor.dart` | List/Set/Map, аналіз `data/students.csv`, звіт |
| 5. Async | `bin/task5_async.dart` | Future, Stream, async/await, file I/O, порівняння продуктивності |
| Бонус | `bin/benchmark.dart`, `test/` | benchmark, unit-тести |

## Структура репозиторію

```text
dart-basics-finichuk/
├── README.md
├── pubspec.yaml
├── analysis_options.yaml
├── .gitignore
├── bin/
│   ├── task1_variables.dart
│   ├── task2_functions.dart
│   ├── task3_classes.dart
│   ├── task4_collections.dart
│   ├── task5_async.dart
│   ├── calculator_app.dart
│   ├── text_analyzer_app.dart
│   └── benchmark.dart
├── lib/
│   ├── models/
│   │   ├── student.dart
│   │   ├── course.dart
│   │   ├── university.dart      # Person, Professor, University
│   │   └── grade_level.dart
│   └── utils/
│       ├── calculator.dart      # Calculator + utility-функції завдання 2.2
│       ├── data_processor.dart
│       ├── text_analyzer.dart
│       ├── csv_loader.dart
│       ├── num_extensions.dart
│       └── paths.dart
├── test/
│   ├── models_test.dart
│   └── utils_test.dart
├── data/students.csv            # sample data для аналізу
├── output/                      # згенеровані звіти та JSON
└── docs/
    ├── results.md               # консольні виводи всіх програм
    └── uml.md                   # UML-діаграма класів
```

## Встановлення Dart SDK

**macOS (Homebrew):**

```bash
brew tap dart-lang/dart
brew install dart
dart --version
```

**Windows:** `choco install dart-sdk` або інсталятор з <https://dart.dev/get-dart>.

**Linux:** інструкція на <https://dart.dev/get-dart>.

Якщо вже встановлено Flutter, Dart SDK входить до його складу (`flutter doctor`, `dart --version`).

## Запуск

```bash
git clone https://github.com/gfinichuk-oss/dart-basics-finichuk.git
cd dart-basics-finichuk
dart pub get
```

| Завдання | Команда |
|---|---|
| 2.1 Змінні та типи | `dart run bin/task1_variables.dart` |
| 2.2 Функції | `dart run bin/task2_functions.dart` |
| 2.3 Калькулятор | `dart run bin/calculator_app.dart` (демо), `dart run bin/calculator_app.dart "2 + 3 * 4"`, `dart run bin/calculator_app.dart -i` (інтерактивно) |
| 2.3 Текстовий аналізатор | `dart run bin/text_analyzer_app.dart` або `dart run bin/text_analyzer_app.dart мій_файл.txt` |
| 3. Університет (ООП) | `dart run bin/task3_classes.dart` |
| 4. Колекції та аналіз даних | `dart run bin/task4_collections.dart` |
| 5. Async (триває близько 10 с через імітацію мережі) | `dart run bin/task5_async.dart` |
| Benchmark | `dart run bin/benchmark.dart` |

### Тести та якість коду

```bash
dart test                  # unit-тести (test/)
dart analyze               # статичний аналіз (lints)
dart format .              # форматування
dart pub global activate coverage
dart pub global run coverage:test_with_coverage   # покриття тестами (coverage/lcov.info)
dart doc                   # документація з коментарів (doc/api)
```

## Приклади використання створених класів

```dart
import 'package:dart_basics_finichuk/models/course.dart';
import 'package:dart_basics_finichuk/models/student.dart';
import 'package:dart_basics_finichuk/models/university.dart';

void main() {
  final university = University(name: 'МНТУ')
    ..addCourse(Course(id: 'CS101', name: 'Основи програмування', description: '', credits: 5, instructor: 'Клименко'))
    ..addCourse(Course(id: 'CS102', name: 'ООП', description: '', credits: 5, instructor: 'Клименко', prerequisites: ['CS101']))
    ..addStudent(Student(id: 'S1', firstName: 'Олена', lastName: 'Коваленко', birthDate: DateTime(2005, 3, 14)));

  university.enrollStudent('S1', 'CS101');                    // можна
  // university.enrollStudent('S1', 'CS102');                 // StateError: prerequisites не виконано
  university.findStudentById('S1')!.addGrade('CS101', 88);
  university.enrollStudent('S1', 'CS102');                    // тепер можна

  print(university.generateStatistics());
}
```

```dart
import 'package:dart_basics_finichuk/utils/calculator.dart';

void main() {
  print(Calculator.evaluate('100 - 15 * (3 + 2) / 5')); // 85.0
  print(formatName('Іван', 'Петренко', middleName: 'Олегович')); // Іван Олегович Петренко
  print(fibonacci(10)); // 55
}
```

## Документація

- [`docs/results.md`](docs/results.md) - консольні виводи всіх програм
- [`docs/uml.md`](docs/uml.md) - UML-діаграма класів
- [`output/analysis_report.txt`](output/analysis_report.txt) - звіт аналізу даних (завдання 4)
- [`output/students.json`](output/students.json) - результат обробки файлів (завдання 5)

## Архітектурні рішення

- **Бізнес-логіка в `lib/`, запуск у `bin/`.** Усе, що можна тестувати (моделі, калькулятор, обробка даних), лежить у `lib/`; файли `bin/` лише демонструють роботу.
- **Інкапсуляція.** Колекції в моделях приватні, назовні повертаються `List.unmodifiable`/`Map.unmodifiable`, зміни йдуть через методи з перевіркою (`addGrade` перевіряє запис на курс і діапазон 0-100).
- **Наслідування.** `Person` (abstract) -> `Student`, `Professor`; поліморфний `role` і `describe()`.
- **Помилки.** Некоректні дані викликають `ArgumentError`/`StateError`/`CalculatorException`/`FormatException`, а не повертають «мовчазні» значення.
- **Калькулятор.** Власний рекурсивний низхідний парсер: пріоритети `+ - * / % ^`, дужки, унарний мінус, `sqrt()`, `abs()`.
- **Продвинуті можливості Dart 3** (бонус): records, pattern matching, sealed-клас, enhanced enum, extension methods, mixin, generics.

## Складнощі та їх розв'язання

| Складність | Розв'язання |
|---|---|
| Кириличні слова в підрахунку частот | Звичайний `\w` не бачить кирилицю, тому використано `RegExp(r'[\p{L}\p{N}]+', unicode: true)` |
| Похибка `0.1 + 0.2` у double | Округлення через власний `roundTo()` (extension) і форматування `toStringAsFixed` |
| Переповнення `factorial` | Для `n > 20` результат не вміщується в 64-бітний `int`, тому кидається `RangeError` |
| Порядок `-2 ^ 2` у калькуляторі | Унарний мінус має нижчий пріоритет, ніж степінь, тому результат -4, а не 4 |
| Callback `onDone` у `listen()` не спрацьовував | `Stream.asFuture()` перехоплює `onDone`/`onError`, тому фінальне повідомлення виводиться після `await` |
| Тест залежить від дати (вік) | Логіку винесено в `ageOn(DateTime)`, у тестах задається фіксована дата |
