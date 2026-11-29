import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/client_term.dart';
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
  Future<List<ClientTerm>> load() =>
      ref.read(clientTermsGatewayProvider).list();

  @override
  Future<void> store(String code, ClientTermData data, {int? order}) =>
      ref.read(clientTermsGatewayProvider).save(code, data, order: order);

  @override
  ClientTermData dataOf(ClientTerm item) => item.data;

  /// El código de un término sale de su singular.
  @override
  String nameOf(ClientTermData data) => data.singular;
}
