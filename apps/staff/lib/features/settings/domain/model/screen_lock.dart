/// Cuándo vuelve la sesión a la pantalla de PIN: tras unos minutos sin uso y, si se quiere,
/// además en cuanto la tablet apaga la pantalla.
class ScreenLock {
  const ScreenLock({required this.minutes, required this.onScreenOff});

  /// Los minutos que se ofrecen: los que tienen sentido en una recepción.
  static const _choices = [1, 2, 3, 5, 10, 15, 30];

  final int minutes;
  final bool onScreenOff;

  ScreenLock copyWith({int? minutes, bool? onScreenOff}) => ScreenLock(
    minutes: minutes ?? this.minutes,
    onScreenOff: onScreenOff ?? this.onScreenOff,
  );

  /// Los que se ofrecen y, si el centro tiene otro (se puede poner por la API), también
  /// ese, en su sitio.
  List<int> get offered => {..._choices, minutes}.toList()..sort();

  @override
  bool operator ==(Object other) =>
      other is ScreenLock &&
      other.minutes == minutes &&
      other.onScreenOff == onScreenOff;

  @override
  int get hashCode => Object.hash(minutes, onScreenOff);
}
