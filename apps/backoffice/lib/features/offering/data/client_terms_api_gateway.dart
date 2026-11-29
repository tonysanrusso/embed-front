import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;

import '../../../core/api/panel_client.dart';
import '../domain/model/client_term.dart';
import '../domain/port/client_terms_gateway.dart';
import 'offering_api_support.dart';

/// Los términos, contra la API del panel.
class ClientTermsApiGateway implements ClientTermsGateway {
  const ClientTermsApiGateway(this._client);

  final PanelClient _client;

  @override
  Future<List<ClientTerm>> list() => guardOffering(() async {
    final terms = await _client.send(
      (api) => api.getBackofficeContentApi().listClientTerms(),
    );
    return [
      for (final term in terms)
        ClientTerm(
          code: term.code,
          order: term.sortOrder,
          data: ClientTermData(
            singular: term.singular,
            plural: term.plural,
            feminine: term.feminine,
            active: term.active,
          ),
        ),
    ];
  });

  @override
  Future<void> save(String code, ClientTermData data, {int? order}) {
    final term = data.normalized;
    return guardOffering(
      () => _client.send(
        (api) => api.getBackofficeContentApi().saveClientTerm(
          code: code,
          clientTermRequest: dto.ClientTermRequest(
            singular: term.singular,
            plural: term.plural,
            feminine: term.feminine,
            sortOrder: order,
            active: term.active,
          ),
        ),
      ),
    );
  }
}
