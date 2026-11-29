import 'pin_employee.dart';

/// Lo que la pantalla de PIN enseña antes de que nadie entre: de qué centro es la tablet y
/// quién puede entrar en ella.
class PinRoster {
  const PinRoster({required this.centerName, required this.employees});

  /// El nombre comercial del centro al que está vinculada la tablet.
  final String centerName;

  /// Las personas del centro, por nombre.
  final List<PinEmployee> employees;
}
