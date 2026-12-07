import '../model/client_term.dart';
import 'offered_gateway.dart';

/// Los términos con los que un centro llama a quien atiende.
abstract interface class ClientTermsGateway
    implements OfferedGateway<ClientTerm, ClientTermData> {}
