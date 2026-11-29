import 'package:embed_backoffice/features/centers/domain/model/center_row.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_status.dart';
import 'package:embed_backoffice/features/centers/domain/model/centers_failure.dart';
import 'package:embed_backoffice/features/centers/domain/model/new_center.dart';
import 'package:embed_backoffice/features/centers/domain/port/centers_gateway.dart';

const peru = Country(code: 'PE', name: 'Perú', currency: 'PEN');
const spain = Country(code: 'ES', name: 'España', currency: 'EUR');

/// Los centros, en memoria: filtra, busca y da de alta como el servidor.
class FakeCentersGateway implements CentersGateway {
  FakeCentersGateway({
    List<CenterRow> rows = const [],
    this.availableCountries = const [peru, spain],
    this.pageSize = 20,
  }) : rows = [...rows];

  final List<CenterRow> rows;
  final List<Country> availableCountries;
  final int pageSize;

  /// Lo que falla la próxima búsqueda, y lo que falla cada alta.
  CentersFailure? searchFailure;
  CentersFailure? createFailure;

  final created = <NewCenter>[];

  @override
  Future<CentersPage> search({
    required CenterStatus? status,
    required String text,
    required int page,
  }) async {
    final failure = searchFailure;
    if (failure != null) {
      searchFailure = null;
      throw failure;
    }
    final wanted = text.trim().toLowerCase();
    final found = [
      for (final row in rows)
        if ((status == null || row.status == status) &&
            (row.tradeName.toLowerCase().contains(wanted) ||
                row.ownerEmail.toLowerCase().contains(wanted)))
          row,
    ];
    final from = page * pageSize;
    return CentersPage(
      rows: found.skip(from).take(pageSize).toList(),
      hasMore: from + pageSize < found.length,
    );
  }

  @override
  Future<List<Country>> countries() async => availableCountries;

  @override
  Future<void> create(NewCenter center) async {
    final failure = createFailure;
    if (failure != null) {
      throw failure;
    }
    created.add(center);
    rows.insert(
      0,
      CenterRow(
        id: 'alta-${created.length}',
        tradeName: center.tradeName,
        status: CenterStatus.trial,
        ownerName: center.ownerName,
        ownerEmail: center.ownerEmail,
        trialEndsOn: center.trialEndsOn,
      ),
    );
  }
}
