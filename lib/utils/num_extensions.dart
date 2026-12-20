/// Extension methods (Dart 2.7+): додаємо методи до існуючого типу [double].
extension DoubleRounding on double {
  /// Округлює число до [places] знаків після коми: `3.14159.roundTo(2) == 3.14`.
  double roundTo(int places) {
    if (places < 0) {
      throw ArgumentError.value(places, 'places', 'Не може бути від\'ємним');
    }
    var factor = 1.0;
    for (var i = 0; i < places; i++) {
      factor *= 10;
    }
    return (this * factor).roundToDouble() / factor;
  }
}
