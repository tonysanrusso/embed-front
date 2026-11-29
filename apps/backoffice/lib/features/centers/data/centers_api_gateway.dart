import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;

import '../../../core/api/panel_client.dart';
import '../domain/model/center_row.dart';
import '../domain/model/center_status.dart';
import '../domain/model/new_center.dart';
import '../domain/port/centers_gateway.dart';
import 'centers_api_support.dart';

/// Los centros, contra la API del panel.
class CentersApiGateway implements CentersGateway {
  const CentersApiGateway(this._client);

  /// Cuántos centros se piden de cada vez.
  static const _pageSize = 20;

  final PanelClient _client;

  @override
  Future<CentersPage> search({
    required CenterStatus? status,
    required String text,
    required int page,
  }) => guardCenters(() async {
    final found = await _client.send(
      (api) => api.getBackofficeCentersApi().listCenters(
        status: status == null ? null : statusDto(status),
        q: optionalText(text),
        page: page,
        size: _pageSize,
      ),
    );
    return CentersPage(
      rows: [
        for (final center in found.content)
          CenterRow(
            id: center.id,
            tradeName: center.tradeName,
            status: statusOf(center.status),
            ownerName: center.ownerName,
            ownerEmail: center.ownerEmail,
            trialEndsOn: dayOf(center.trialEndsOn),
            paidUntil: dayOf(center.paidUntil),
          ),
      ],
      hasMore: found.page.number + 1 < found.page.totalPages,
    );
  });

  @override
  Future<List<Country>> countries() => guardCenters(() async {
    final countries = await _client.send(
      (api) => api.getBackofficeCentersApi().listCountries(),
    );
    return [
      for (final country in countries)
        Country(
          code: country.code,
          name: country.name,
          currency: country.currency,
        ),
    ];
  });

  @override
  Future<void> create(NewCenter center) => guardCenters(
    () => _client.send(
      (api) => api.getBackofficeCentersApi().createCenter(
        centerCreateRequest: dto.CenterCreateRequest(
          tradeName: center.tradeName.trim(),
          // Sin país elegido no se llega aquí: el formulario no deja.
          countryCode: center.countryCode!,
          ownerName: center.ownerName.trim(),
          ownerEmail: center.ownerEmail.trim(),
          ownerPhone: optionalText(center.ownerPhone),
          trialEndsOn: dateText(center.trialEndsOn),
          internalNotes: optionalText(center.notes),
        ),
      ),
    ),
  );
}
