import '../model/data_exports.dart';

/// Las copias de los datos del centro. Las operaciones lanzan `SettingsFailure`.
abstract interface class DataExportsGateway {
  /// Las pedidas, la más reciente primero.
  Future<DataExports> exports();

  /// Pide la copia de todo el centro. No la genera: se prepara aparte, y la lista dice
  /// cuándo está lista.
  Future<void> requestCenterExport();

  /// Descarga el archivo de una copia lista a un fichero temporal del dispositivo y
  /// devuelve dónde ha quedado. [onProgress] recibe la parte descargada, de 0 a 1, o
  /// `null` si no se sabe cuánto pesa.
  Future<String> fetch(
    DataExport export, {
    required void Function(double? fraction) onProgress,
  });

  /// Borra el fichero temporal de una descarga.
  Future<void> discard(String path);
}
