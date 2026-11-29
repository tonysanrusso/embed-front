import 'package:embed_shared/templates/template_content.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/base_text.dart';
import 'offering_ports.dart';

// No es autoDispose: quien lo usa puede dejar de mirar a mitad de guardar.
final baseTextsEditorProvider = Provider<BaseTextsEditor>(BaseTextsEditor.new);

/// Lo que se hace con los textos base de un país. Cada cambio vuelve a pedir la lista, y
/// no acaba hasta tenerla. Lanza `OfferingFailure`.
class BaseTextsEditor {
  const BaseTextsEditor(this._ref);

  final Ref _ref;

  Future<void> create(
    String countryCode,
    TemplateKind kind,
    String name,
    TemplateContent content,
  ) async {
    await _ref
        .read(baseTextsGatewayProvider)
        .create(countryCode, kind, name, content);
    await _refresh(countryCode);
  }

  Future<void> publish(
    String countryCode,
    BaseText text,
    TemplateContent content,
  ) async {
    await _ref.read(baseTextsGatewayProvider).publish(text.id, content);
    await _refresh(countryCode);
  }

  Future<void> update(
    String countryCode,
    BaseText text, {
    required String name,
    required bool active,
  }) async {
    await _ref
        .read(baseTextsGatewayProvider)
        .update(text.id, name: name, active: active);
    await _refresh(countryCode);
  }

  Future<void> _refresh(String countryCode) =>
      _ref.refresh(baseTextsProvider(countryCode).future);
}
