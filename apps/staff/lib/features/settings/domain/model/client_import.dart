/// Qué pasa con una fila del archivo.
enum ImportRowStatus {
  /// No se importa: le falta algo o algo no vale.
  invalid,

  /// Vale, pero tiene el teléfono o el documento de una ficha que ya existe o de otra
  /// fila anterior. Solo se importa si se pide.
  duplicate,

  /// Se importa.
  valid,
}

/// Una fila del archivo, ya leída.
class ImportRow {
  const ImportRow({
    required this.number,
    required this.status,
    this.name,
    this.phone,
    this.problems = const [],
    this.duplicateOfName,
    this.duplicateOfRow,
  });

  /// Su número en el archivo, contando la fila de títulos.
  final int number;
  final ImportRowStatus status;
  final String? name;
  final String? phone;

  /// Por qué no vale, como lo dice el servidor.
  final List<String> problems;

  /// La ficha que ya existe con su teléfono o su documento.
  final String? duplicateOfName;

  /// La fila anterior del archivo con su teléfono o su documento.
  final int? duplicateOfRow;
}

/// Un archivo subido y revisado, del que todavía no se ha creado ninguna ficha.
class ClientImportPreview {
  const ClientImportPreview({
    required this.id,
    required this.fileName,
    required this.rows,
  });

  final String id;
  final String fileName;
  final List<ImportRow> rows;

  List<ImportRow> of(ImportRowStatus status) => [
    for (final row in rows)
      if (row.status == status) row,
  ];

  int count(ImportRowStatus status) =>
      rows.where((row) => row.status == status).length;

  /// Cuántas fichas se crearían.
  int importable({required bool withDuplicates}) =>
      count(ImportRowStatus.valid) +
      (withDuplicates ? count(ImportRowStatus.duplicate) : 0);
}
