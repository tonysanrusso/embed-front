import 'package:embed_shared/templates/template_content.dart';

import '../model/base_text.dart';

/// Los textos base de la plataforma. Las operaciones lanzan `OfferingFailure`.
abstract interface class BaseTextsGateway {
  /// Los de ese país, por su clase y su nombre; también los retirados.
  Future<List<BaseText>> list(String countryCode);

  /// Da de alta uno, que nace con su primera versión ya publicada.
  Future<void> create(
    String countryCode,
    TemplateKind kind,
    String name,
    TemplateContent content,
  );

  /// Publica una versión nueva. Las anteriores no cambian, ni las copias de los centros.
  Future<void> publish(String id, TemplateContent content);

  /// Le cambia el nombre, o lo retira o lo vuelve a ofrecer.
  Future<void> update(String id, {required String name, required bool active});
}
