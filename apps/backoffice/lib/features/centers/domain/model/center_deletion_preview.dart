/// Lo que se va a borrar al eliminar un centro, para verlo antes de confirmar.
class CenterDeletionPreview {
  const CenterDeletionPreview({
    required this.tradeName,
    required this.clients,
    required this.appointments,
    required this.sales,
    required this.signedDocuments,
    required this.photos,
    required this.devices,
    required this.accounts,
    this.lastFullExportAt,
  });

  /// Cómo se llama ahora mismo: es lo que hay que escribir para confirmar.
  final String tradeName;
  final int clients;
  final int appointments;

  /// Las ventas cobradas.
  final int sales;
  final int signedDocuments;
  final int photos;

  /// Los dispositivos vinculados, que volverán a la pantalla de vincular.
  final int devices;

  /// La última vez que el centro se llevó la copia de todos sus datos, en la hora de quien
  /// mira el panel; `null` si no lo ha hecho nunca.
  final DateTime? lastFullExportAt;

  /// Las cuentas con las que se entra a administrarlo.
  final List<DeletionAccount> accounts;

  /// Lo escrito es el nombre del centro. No cuentan las mayúsculas ni los espacios de los
  /// lados, igual que en el servidor.
  bool confirmedBy(String typed) =>
      typed.trim().toLowerCase() == tradeName.trim().toLowerCase();
}

/// Una cuenta de acceso del centro y lo que pasa con ella al eliminarlo.
class DeletionAccount {
  const DeletionAccount({
    required this.email,
    required this.fullName,
    required this.kept,
  });

  final String email;
  final String fullName;

  /// Se conserva: con ella se entra también al panel.
  final bool kept;
}
