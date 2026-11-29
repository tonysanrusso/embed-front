/// Cómo llama el centro a quien atiende: clienta, cliente, paciente. Con ello se escriben
/// los textos de la app que hablan de su clientela.
class ClientTerm {
  const ClientTerm({
    required this.singular,
    required this.plural,
    required this.feminine,
  });

  /// En minúsculas: «paciente».
  final String singular;
  final String plural;

  /// Género gramatical del término. El masculino hace de genérico.
  final bool feminine;
}

/// El centro de quien ha entrado, con lo que condiciona el uso de la app.
class OwnCenter {
  const OwnCenter({
    required this.tradeName,
    required this.currency,
    required this.phonePrefix,
    required this.suspended,
    required this.sessionLockMinutes,
    required this.lockOnScreenOff,
    required this.clientTerm,
    required this.clinicalRecord,
    required this.clinicalPhotos,
  });

  final String tradeName;

  /// La moneda en la que cobra, por su código: `PEN`.
  final String currency;

  /// El prefijo telefónico de su país, con su signo: `+51`.
  final String phonePrefix;

  /// Centro suspendido: la app es solo de consulta y el back rechaza cualquier cambio.
  final bool suspended;

  /// Minutos sin uso tras los que la sesión vuelve a la pantalla de PIN.
  final int sessionLockMinutes;

  /// Además, la sesión vuelve a la pantalla de PIN en cuanto la tablet apaga la pantalla.
  final bool lockOnScreenOff;

  final ClientTerm clientTerm;

  /// El centro tiene encendida la ficha clínica: cuestionarios, consentimientos, alertas y
  /// notas de sesión. Sin ella, nada de eso se pide ni se enseña.
  final bool clinicalRecord;

  /// El centro tiene encendidas las fotos clínicas, que se guardan en la ficha.
  final bool clinicalPhotos;
}
