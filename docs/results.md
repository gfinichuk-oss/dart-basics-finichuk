# Результати виконання програм
Усі виводи нижче - **реальний консольний вивід** програм (`dart run bin/<файл>.dart`), знятий на Dart SDK 3.14.4 (linux_x64). Час виконання (мс/мкс) і вік студентів залежать від комп'ютера та дати запуску.
Згенеровані файли: [`output/analysis_report.txt`](../output/analysis_report.txt), [`output/students.json`](../output/students.json), [`output/async_results.json`](../output/async_results.json).

## Завдання 2.1 - змінні, типи даних, null safety

Команда: `dart run bin/task1_variables.dart`

```text
=== Dart Variables & Types Demo ===

--- Числа: int, double, num ---
students=25, averageGrade=87.5, anything=10.5
inferred має тип int, ratio=0.875

--- Математичні операції ---
17 + 5 = 22
17 - 5 = 12
17 * 5 = 85
17 / 5 = 3.4   (звичайне ділення завжди double)
17 ~/ 5 = 3   (цілочисельне ділення)
17 % 5 = 2   (остача)
(-7) % 3 = 2, (-7).remainder(3) = -1
pow(2, 10) = 1024, sqrt(144) = 12.0
max(3, 9) = 9, min(3, 9) = 3
5 & 3 = 1, 5 | 3 = 7, 5 << 2 = 20
counter після ++, +=5, ~/=3: 5
0.1 + 0.2 = 0.30000000000000004   (похибка подвійної точності!)
round/floor/ceil для 7.5: 8/7/8
3.14159.toStringAsFixed(2) = 3.14

--- Перетворення типів (type conversion) ---
int.parse("42") = 42, double.parse("3.14") = 3.14
int.tryParse("abc") = null
3.99.toInt() = 3, 7.toDouble() = 7.0
255.toRadixString(2) = 11111111, 255.toRadixString(16) = ff
num.parse("12.5") = 12.5, runtimeType: int
int.parse("12x") кинув FormatException: Invalid radix-10 number

--- Рядки: операції та інтерполяція ---
Повне ім'я: Григорій Фінічук, довжина: 16
Вираз у рядку: 2 + 3 = 5
Конкатенація: Григорій Фінічук
Повторення: -=-=-=-=-=-=-=-=-=-=

--- Багаторядкові рядки та escape-послідовності ---
Перший рядок
  Другий (з відступом)
Третій рядок
Табуляція:	так
Новий рядок, лапка ' і \ слеш, символ ©
Raw-рядок не обробляє escape: C:\dart\new\table\n

--- Методи String ---
trim: "Dart — мова для мобільних застосунків"
toUpperCase: DART — МОВА ДЛЯ МОБІЛЬНИХ ЗАСТОСУНКІВ
toLowerCase: dart — мова для мобільних застосунків
contains("мова"): true
startsWith("Dart"): true, endsWith("."): false
indexOf("мова"): 7
substring(0, 4): Dart
replaceAll("мобільних", "веб"): Dart — мова для веб застосунків
split(" "): [Dart, —, мова, для, мобільних, застосунків]
padLeft(8, "."): ......42, padRight: 42......|
reverse: тівирП
codeUnitAt(0) для "A": 65, runes "Дарт": [1044, 1072, 1088, 1090]
compareTo: -1  (від'ємне: apple < banana)
isEmpty: true, isNotEmpty: true
StringBuffer: 1, 2, 3, 4, 5

--- Boolean: логіка та порівняння ---
isStudent && !hasDebt = true
isStudent || hasDebt = true
isStudent ^ hasDebt (XOR) = true
x == y: false, x != y: true, x < y: true, x >= y: false
Діапазон 1..10: true, парне: false, непарне: true
Short-circuit (&& зупиняється на першому false):
   обчислено A -> false
   результат: false (B навіть не обчислювалось)

--- Умовні вирази ---
Бал 73: склав
switch expression: задовільно
enhanced enum: Задовільно
if/else: B
Порожній список це: порожній

--- List ---
numbers: [5, 3, 8, 1, 9, 2, 7], length: 7, first: 5, last: 7
sort(): [1, 2, 3, 5, 7, 8, 9], reversed: [9, 8, 7, 5, 3, 2, 1]
contains(8): true, indexOf(8): 5
sublist(1, 4): [2, 3, 5]
List.generate(5, i*i): [0, 1, 4, 9, 16]
List.filled(3, 0): [0, 0, 0]
spread: [1, 2, 3, 5, 7, 8, 9, 10, 11]
collection for/if (парні x10): [20, 80, 100]

--- Set (унікальні значення) ---
tags (дублікати зникли): {dart, flutter, git}, length: 3
add("git") -> false (вже був), add("sql") -> true
union: {1, 2, 3, 4, 5}, intersection: {3, 4}, difference: {1, 2}
[1, 1, 2, 2, 3].toSet(): {1, 2, 3}

--- Map (ключ -> значення) ---
grades: {Dart: 90, SQL: 80, Flutter: 95, Git: 80}
containsKey("Dart"): true, grades["Rust"]: null
keys: [Dart, SQL, Flutter, Git], values: [90, 80, 95, 80]
   Dart     -> 90
   SQL      -> 80
   Flutter  -> 95
   Git      -> 80
після remove/removeWhere(<85): {Dart: 90, Flutter: 95}
Map.fromIterables: {a: 1, b: 2}
map(): {DART: 9.0, FLUTTER: 9.5}

--- Nullable-типи та null-оператори ---
nonNullable: завжди є значення, nickname: null
nickname?.length (безпечний виклик): null
nickname ?? "немає" (значення за замовчуванням): немає
після ??=: Гриць
city ??= "Львів" залишив: Київ
type promotion: parsed.isEven = true
null-check pattern (Dart 3): value = 99
maybeList?[0]: null, maybeList?.length ?? 0: 0
settings?["lang"]: uk
mustExist! кинув помилку: Null check operator used on a null value

--- late та required ---
late: ініціалізовано пізніше
late final оголошено, але ще не обчислено
   (late-ініціалізація виконана саме зараз)
lazy = config-v1
lazy вдруге (без повторного обчислення) = config-v1
Вітаю, Олено!
Вітаю, пане Петренко!

--- Records та destructuring ---
minMax([4,9,1,7]) -> min=1, max=9
record: Ліна, 20

--- Pattern matching + sealed class ---
area(Circle(2)) = 12.57
area(Rectangle(3, 4)) = 12.0

--- Extension, mixin, generics, cascade ---
"dart".capitalize() = Dart
   [LOG] сервіс запущено
firstOr<int>([], -1) = -1, firstOr(["a"], "z") = a
cascade: [1, 2, 3, 4]
```

## Завдання 2.2 - функції

Команда: `dart run bin/task2_functions.dart`

```text
=== Dart Functions Demo ===

--- 1. Звичайні функції ---
calculateSum(7, 5) = 12
calculateAverage([80, 90.5, 70]) = 80.17
calculateAverage([]) -> ArgumentError: Список не може бути порожнім

--- 2. Optional / named / default параметри ---
Григорій Фінічук
Григорій Леонідович Фінічук
ГРИГОРІЙ ФІНІЧУК
ІВАН ОЛЕГОВИЧ ПЕТРЕНКО
Олена (Київ)
Олена, 19 р. (Київ)
Олена, 19 р. (Львів)
area(width: 3, height: 4.5) = 13.5

--- 2b. Функція як значення (typedef, tear-off, higher-order) ---
  10 додати 4 = 14.0
  10 відняти 4 = 6.0
  10 помножити 4 = 40.0
  10 розділити 4 = 2.5
applyTwice(x -> x * 3, 2) = 18

--- 3. Анонімні функції: map / where / fold / reduce ---
numbers:  [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
map (n*n): [1, 4, 9, 16, 25, 36, 49, 64, 81, 100]
where (парні): [2, 4, 6, 8, 10]
fold (сума): 55, reduce (добуток перших 5): 120
any(>9): true, every(>0): true
Імена з великої: [Анна, Богдан, Віра]

--- 3b. Closures та scope ---
counterA: 1, 2, 3
counterB (незалежний): 1
multiplier(2)(21) = 42.0, multiplier(1.2)(100) = 120.0
Scope: зовнішня + внутрішня
Scope: змінена + внутрішня
compose(trim, upper+!)("  привіт ") = ПРИВІТ!

--- 4. Рекурсивні функції ---
fibonacci(0..11) = [0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89]
fibonacci(30) = 832040
factorial(5) = 120, factorial(10) = 3628800, factorial(20) = 2432902008176640000
factorial(25) -> RangeError: Для n > 20 результат переповнює int
fibonacci(-1) -> ArgumentError: Має бути невід'ємним
```

## Deliverable 2.3 - консольний калькулятор

Команда: `dart run bin/calculator_app.dart`

```text
=== Консольний калькулятор ===
2 + 3 * 4                  = 14
(2 + 3) * 4                = 20
10 / 4                     = 2.5
17 % 5                     = 2
2 ^ 10                     = 1024
-2 ^ 2                     = -4
2 ^ -1                     = 0.5
sqrt(144) + abs(-5)        = 17
100 - 15 * (3 + 2) / 5     = 85
1 / 0                      = ПОМИЛКА: Ділення на нуль
2 + * 3                    = ПОМИЛКА: Очікувалось число на позиції 5, знайдено "*"
(1 + 2                     = ПОМИЛКА: Відсутня закриваюча дужка
foo(3)                     = ПОМИЛКА: Невідома функція "foo"

Базові операції:
add(2, 3) = 5
divide(7, 2) = 3.5
percentOf(15, 200) = 30
squareRoot(2) = 1.4142135624
```

## Deliverable 2.3 - текстовий аналізатор

Команда: `dart run bin/text_analyzer_app.dart`

```text
=== Текстовий аналізатор ===
Файл не вказано, аналізую вбудований текст:

Символів (всього):        294
Символів (без пробілів):  253
Слів:                     41
Унікальних слів:          36
Речень:                   6
Рядків:                   3
Голосних літер:           94
Середня довжина слова:    5.93
Найдовше слово:           практикуватися
Топ слів:
  dart           4
  для            2
  застосунків    2
  dart-код       1
  flutter        1
  google         1
```

## Завдання 3 - система управління університетом

Команда: `dart run bin/task3_classes.dart`

```text
=== University Management System Demo ===
Створено: University(МНТУ ім. Юрія Бугая: 0 студентів, 0 викладачів, 0 курсів)

--- Викладачі ---
  Professor(Олександр Клименко, кафедра: Комп'ютерні науки, курсів: 0)
  Professor(Наталія Іваненко, кафедра: Математика, курсів: 0)

--- Курси ---
  Course(CS101: Основи програмування, 5 кр., викладач: Клименко)
  Course(MATH101: Вища математика, 6 кр., викладач: Іваненко)
  Course(CS102: Об'єктно-орієнтоване програмування, 5 кр., викладач: Клименко, prerequisites: CS101)
  Course(MOB301: Мобільна розробка (Flutter), 6 кр., викладач: Клименко, prerequisites: CS101+CS102)

--- Студенти ---
  Student(S001, Григорій Фінічук, 20 р., курс 2, GPA: 0.0)
  Student(S002, Олена Коваленко, 21 р., курс 3, GPA: 0.0)
  Student(S003, Максим Шевченко, 19 р., курс 1, GPA: 0.0)
  Student(S004, Софія Бондаренко, 20 р., курс 2, GPA: 0.0)

--- Запис на курси (бізнес-логіка prerequisites) ---
Усі записані на CS101: Фінічук, Коваленко, Шевченко, Бондаренко
Очікувана відмова: Григорій Фінічук не виконав prerequisites курсу CS102: CS101

--- Оцінки ---
  Григорій Фінічук     GPA= 81.0  рівень: Добре        складено: [CS101, MATH101]
  Олена Коваленко      GPA= 95.0  рівень: Відмінно     складено: [CS101]
  Максим Шевченко      GPA= 56.5  рівень: Незадовільно складено: [MATH101]
  Софія Бондаренко     GPA= 79.0  рівень: Добре        складено: [CS101]
Після CS101=88: Григорій Фінічук записаний на CS102 і має 91
Доступні курси для S002: [MATH101, CS102]
Оцінка 150 відхилена: Оцінка має бути в межах 0-100
Оцінка без запису на курс відхилена: Студент Олена Коваленко не записаний на курс MATH101

--- CRUD ---
removeStudent(S003) = true, removeStudent(S999) = false
findStudentById(S003) = null
Дублікат id відхилено: Студент з таким id вже існує

--- Поліморфізм (List<Person>) ---
  [Professor] Олександр Клименко, 46 р.
  [Professor] Наталія Іваненко, 51 р.
  [Student] Григорій Фінічук, 20 р.
  [Student] Олена Коваленко, 21 р.
  [Student] Софія Бондаренко, 20 р.

--- JSON (toJson / fromJson) ---
{"id":"S001","firstName":"Григорій","lastName":"Фінічук","birthDate":"2006-04-12T00:00:00.000","year":2,"enrolledCourses":["CS101","MATH101","CS102"],"grades":{"CS101":88.0,"MATH101":74.0,"CS102":91.0},"skills":["dart","git"]}
Відновлено з JSON: Student(S001, Григорій Фінічук, 20 р., курс 2, GPA: 84.3), оцінки: {CS101: 88.0, MATH101: 74.0, CS102: 91.0}

--- Статистика університету ---
  university         МНТУ ім. Юрія Бугая
  students           3
  professors         2
  courses            4
  averageGpa         86.11
  bestStudent        Олена Коваленко
  passRate           100.0
  studentsPerCourse  {CS101: 3, MATH101: 1, CS102: 1, MOB301: 0}
```

## Завдання 4 - колекції та аналіз даних

Команда: `dart run bin/task4_collections.dart`

```text
=== Dart Collections & Data Processing Demo ===

--- Lists: sorting, filtering, map / where / fold / reduce ---
вихідний список:      [12, 7, 3, 18, 25, 9, 4, 30, 15]
парні (where):        [12, 18, 4, 30]
x * 2 (map):          [24, 14, 6, 36, 50, 18, 8, 60, 30]
сума (fold):          123
максимум (reduce):    30
за зростанням:        [3, 4, 7, 9, 12, 15, 18, 25, 30]
за спаданням:         [30, 25, 18, 15, 12, 9, 7, 4, 3]
перші 3 / останні 2:  [3, 4, 7] / [25, 30]
takeWhile(<10):       [3, 4, 7, 9]
firstWhere(>20):      25
індекс max:           7
слова за довжиною:    [git, sql, dart, docker, flutter]
expand (flatMap):     [1, 2, 3, 4, 5]

--- Sets: унікальність, union, intersection, difference ---
dartTeam:       {dart, flutter, git, firebase}
backTeam:       {sql, git, docker, dart}
union:          {dart, flutter, git, firebase, sql, docker}
intersection:   {dart, git}
difference:     {flutter, firebase}
subset?         true
без дублікатів: [1, 2, 3, 5]
унікальні навички всіх студентів (12 осіб): [c++, dart, docker, figma, firebase, flutter, git, html, java, python, sql]
спільні курси S001, S002, S005: {CS101, CS102}

--- Maps: підрахунок, групування, перетворення ---
частоти слів: {dart: 4, це: 2, а: 1, flutter: 2, для: 1, мобільних: 1, використовує: 1}
найчастіше слово: dart (4 разів)
Курс 1: Бондаренко, Кравченко, Поліщук, Руденко
Курс 2: Шевченко, Ткаченко, Шевчук, Гончар
Курс 3: Коваленко, Мельник, Олійник, Лисенко
середні оцінки за курсами: {CS101: 74.92, CS102: 80.8, MOB301: 87.0, DB201: 73.0, MATH101: 75.0, NET201: 68.33}
invert (оцінка -> курс): {74.92: CS101, 80.8: CS102, 87.0: MOB301, 73.0: DB201, 75.0: MATH101, 68.33: NET201}
курси з середнім >= 75: [CS102, MOB301, MATH101]

--- Advanced: вкладені колекції, власне сортування, records ---
Топ-5 навичок:
  git        6: Коваленко, Бондаренко, Мельник, Кравченко, Шевчук, Руденко
  dart       5: Коваленко, Шевченко, Ткаченко, Шевчук, Лисенко
  sql        4: Шевченко, Мельник, Олійник, Гончар
  flutter    3: Коваленко, Ткаченко, Лисенко
  python     3: Бондаренко, Олійник, Гончар
Сортування: курс ↓, GPA ↓:
  курс 3  Олена Коваленко      91.7
  курс 3  Юрій Лисенко         84.5
  курс 3  Ірина Олійник        80.0
  курс 3  Андрій Мельник       55.0
  курс 2  Дарина Ткаченко      93.0
Найкращий: Дарина Ткаченко (93.0), найслабший: Андрій Мельник (55.0)

--- DATA ANALYSIS: data/students.csv -> звіт ---
Студентів у вибірці: 12
Середній GPA: 74.26

Рейтинг за GPA (топ-5):
  1. Дарина Ткаченко        93.0
  2. Олена Коваленко        91.67
  3. Софія Бондаренко       87.5
  4. Юрій Лисенко           84.5
  5. Ірина Олійник          80.0

Розподіл за рівнями успішності:
  Відмінно       ## 2
  Задовільно     ### 3
  Добре          #### 4
  Незадовільно   ### 3

Середні оцінки за курсами:
  CS101     74.92  ===============
  CS102     80.80  ================
  MOB301    87.00  =================
  DB201     73.00  ===============
  MATH101   75.00  ===============
  NET201    68.33  ==============

Курси за кількістю незданих (оцінка < 60):
  CS101: 2, NET201: 1, MATH101: 1, DB201: 1

Performance: 200 повторів сортування+агрегації - 33 мс

Звіт збережено: output/analysis_report.txt
```

## Завдання 5 - асинхронне програмування

Команда: `dart run bin/task5_async.dart`

```text
=== Dart Async Programming Demo ===

--- Future + async/await ---
Отримано за 1005 мс: {"id":"S001","name":"Олена Коваленко"}

--- Послідовно (await по черзі) vs паралельно (Future.wait) ---
Послідовно: 4 запити за 4004 мс
Паралельно (Future.wait): 4 запити за 1003 мс
Прискорення: ×4.0

--- Обробка помилок ---
try/catch: Студента S999 не знайдено (404)
catchError зі значенням за замовчуванням: {"id":"?","name":"невідомий"}
finally: помилка; finally виконується завжди
Future.wait з catchError всередині: 2 результати (другий = fallback)

--- Timeout ---
timeout(300 мс) спрацював: TimeoutException після 300 мс

--- Порядок виконання: microtask / event queue ---
1 синхронний код  ->  2 microtask  ->  3 event (Timer.run)

--- Streams: listen, transform, await for ---
listen():
  stream завершився, отримано: [Коваленко, Шевченко, Бондаренко]
transform: where + map + take:
  Олена Коваленко (91.7)
  Софія Бондаренко (87.5)
  Дарина Ткаченко (93.0)
await for + агрегація:
  опрацьовано 12 студентів, середній GPA = 74.26
broadcast stream (кілька слухачів) + StreamController:
  сума = 21, парні = [2, 4, 6]

--- File I/O: Read (CSV) -> Process -> Write (JSON) ---
Read:    прочитано 12 студентів з data/students.csv
Process: 9 студентів з GPA >= 60 (відсортовано за GPA)
Write:   збережено output/students.json (3277 байт)
Перевірка round-trip (save -> load): дані збігаються

--- Обробка помилок файлових операцій ---
Файл не існує -> FileSystemException: Cannot open file
Пошкоджений JSON -> FormatException: Unexpected character

--- Performance comparison: sync vs async I/O, 2000 студентів ---
sync  write+read: 60 мс (2000 записів)
async write+read: 66 мс (2000 записів)
Висновок: для одного файлу різниця мала; async виграє, коли поки йде I/O, програма виконує інші задачі (UI, мережа), а не блокується.

Підсумок збережено: output/async_results.json
```

## Benchmark - продуктивність

Команда: `dart run bin/benchmark.dart`

```text
=== Performance benchmarks ===

Fibonacci(32): рекурсія vs ітерація vs мемоізація
  рекурсивний fibonacci(32)              20214 мкс   (результат: 2178309)
  ітеративний (×1000 повторів)             639 мкс   (результат: 2178309)
  мемоізація (×1000 повторів)            15889 мкс   (результат: 2178309)
  -> рекурсія повільніша за один виклик ітерації приблизно у 31634 разів
  -> один виклик мемоізації: ~15.9 мкс

Сума 1..1 000 000: цикл vs fold vs reduce
  for-цикл                                5148 мкс   (результат: 500000500000)
  fold                                    4603 мкс   (результат: 500000500000)
  reduce                                  5023 мкс   (результат: 500000500000)

Склеювання 20 000 рядків: оператор + vs StringBuffer
  s += "x" у циклі                       23210 мкс   (результат: 20000)
  StringBuffer.write                      4183 мкс   (результат: 20000)

Пошук у 100 000 елементах: List.contains vs Set.contains (1000 пошуків)
  List.contains                          74321 мкс   (результат: 1000)
  Set.contains                             692 мкс   (результат: 1000)
```
