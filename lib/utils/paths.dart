import 'dart:io';

/// Корінь проєкту (папка, що містить `bin/`) - незалежно від поточної директорії.
///
/// Працює для `dart run bin/taskN.dart` та `dart bin/taskN.dart`.
String get projectRoot => File.fromUri(Platform.script).parent.parent.path;

/// Абсолютний шлях усередині проєкту: `projectPath('data/students.csv')`.
String projectPath(String relative) =>
    '$projectRoot${Platform.pathSeparator}${relative.replaceAll('/', Platform.pathSeparator)}';
