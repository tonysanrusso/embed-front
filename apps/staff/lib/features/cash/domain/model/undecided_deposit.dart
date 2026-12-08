import 'appointment_ending.dart';

/// El adelanto de una cita que ya no va a ocurrir y del que aún no se ha decidido nada:
/// sigue cobrado, a la espera de que se devuelva o pase a saldo a favor.
class UndecidedDeposit {
  const UndecidedDeposit({
    required this.appointmentId,
    required this.clientName,
    required this.appointmentAt,
    required this.ending,
    required this.amount,
    required this.currency,
  });

  final String appointmentId;
  final String clientName;

  /// Cuándo era la cita, en la hora de la sede.
  final DateTime appointmentAt;

  /// Por qué no se va a hacer.
  final AppointmentEnding ending;

  final double amount;
  final String currency;
}
