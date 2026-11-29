import 'package:embed_backoffice/features/offering/domain/model/base_text.dart';
import 'package:embed_backoffice/features/offering/domain/model/offering_failure.dart';
import 'package:embed_backoffice/features/offering/domain/port/base_texts_gateway.dart';
import 'package:embed_shared/templates/template_content.dart';

/// Los textos base, en memoria: publicar sube la versión, y no deja dos de la misma clase
/// con el mismo nombre en un país, como el servidor.
class FakeBaseTextsGateway implements BaseTextsGateway {
  FakeBaseTextsGateway({Map<String, List<BaseText>> texts = const {}})
    : _texts = {
        for (final MapEntry(key: country, value: list) in texts.entries)
          country: [...list],
      };

  final Map<String, List<BaseText>> _texts;

  /// Cuándo se publica lo que se publique.
  final DateTime today = DateTime(2026, 11, 21, 10);

  /// Lo que falla cada cambio, mientras esté puesto.
  OfferingFailure? changeFailure;

  List<BaseText> of(String countryCode) => _texts[countryCode] ?? const [];

  BaseText byName(String name) =>
      _texts.values.expand((list) => list).firstWhere((t) => t.name == name);

  void _fail() {
    final failure = changeFailure;
    if (failure != null) {
      throw failure;
    }
  }

  void _requireFree(
    String countryCode,
    TemplateKind kind,
    String name, {
    String? except,
  }) {
    if (of(countryCode).any(
      (other) =>
          other.id != except &&
          other.kind == kind &&
          other.name.toLowerCase() == name.toLowerCase(),
    )) {
      throw const OfferingFailure(OfferingFailureReason.nameTaken);
    }
  }

  void _replace(String id, BaseText Function(BaseText) change) {
    for (final list in _texts.values) {
      final at = list.indexWhere((text) => text.id == id);
      if (at >= 0) {
        list[at] = change(list[at]);
      }
    }
  }

  @override
  Future<List<BaseText>> list(String countryCode) async => [...of(countryCode)];

  @override
  Future<void> create(
    String countryCode,
    TemplateKind kind,
    String name,
    TemplateContent content,
  ) async {
    _fail();
    _requireFree(countryCode, kind, name.trim());
    final list = _texts.putIfAbsent(countryCode, () => []);
    list.add(
      BaseText(
        id: 'nuevo-${list.length + 1}',
        kind: kind,
        name: name.trim(),
        active: true,
        version: 1,
        content: content,
        publishedOn: today,
      ),
    );
  }

  @override
  Future<void> publish(String id, TemplateContent content) async {
    _fail();
    _replace(
      id,
      (text) => BaseText(
        id: text.id,
        kind: text.kind,
        name: text.name,
        active: text.active,
        version: text.version + 1,
        content: content,
        publishedOn: today,
      ),
    );
  }

  @override
  Future<void> update(
    String id, {
    required String name,
    required bool active,
  }) async {
    _fail();
    final country = _texts.entries
        .firstWhere((entry) => entry.value.any((text) => text.id == id))
        .key;
    final current = of(country).firstWhere((text) => text.id == id);
    _requireFree(country, current.kind, name.trim(), except: id);
    _replace(
      id,
      (text) => BaseText(
        id: text.id,
        kind: text.kind,
        name: name.trim(),
        active: active,
        version: text.version,
        content: text.content,
        publishedOn: text.publishedOn,
      ),
    );
  }
}
