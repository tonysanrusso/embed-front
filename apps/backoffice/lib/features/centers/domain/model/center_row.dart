import 'center_status.dart';

/// Un centro, como sale en la lista.
class CenterRow with CenterDeadline {
  const CenterRow({
    required this.id,
    required this.tradeName,
    required this.status,
    required this.ownerEmail,
    this.ownerName,
    this.trialEndsOn,
    this.paidUntil,
  });

  final String id;
  final String tradeName;
  @override
  final CenterStatus status;

  /// Quién lo lleva: su primera administradora.
  final String? ownerName;
  final String ownerEmail;

  @override
  final DateTime? trialEndsOn;
  @override
  final DateTime? paidUntil;
}

/// Un tramo de la lista de centros, del alta más reciente a la más antigua.
class CentersPage {
  const CentersPage({required this.rows, required this.hasMore});

  final List<CenterRow> rows;

  /// Quedan más por pedir.
  final bool hasMore;
}
