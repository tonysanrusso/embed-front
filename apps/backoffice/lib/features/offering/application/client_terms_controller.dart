import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/client_term.dart';
import '../domain/port/client_terms_gateway.dart';
import 'offered_controller.dart';
import 'offering_ports.dart';

final clientTermsControllerProvider =
    AsyncNotifierProvider.autoDispose<ClientTermsController, List<ClientTerm>>(
      ClientTermsController.new,
    );

/// Los términos con los que un centro puede llamar a quien atiende.
class ClientTermsController
    extends OfferedController<ClientTerm, ClientTermData> {
  @override
  ClientTermsGateway gateway() => ref.read(clientTermsGatewayProvider);

  @override
  ClientTermData dataOf(ClientTerm item) => item.data;

  /// El código de un término sale de su singular.
  @override
  String nameOf(ClientTermData data) => data.singular;
}
