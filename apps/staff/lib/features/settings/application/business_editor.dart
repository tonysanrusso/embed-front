import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/branch_contact.dart';
import '../domain/model/business_data.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final businessEditorProvider = Provider<BusinessEditor>(BusinessEditor.new);

/// Cambia los datos del negocio. Las operaciones lanzan `SettingsFailure`.
class BusinessEditor {
  const BusinessEditor(this._ref);

  final Ref _ref;

  /// Guarda los datos y devuelve cómo han quedado.
  Future<BusinessData> save(BusinessData data) async {
    final saved = await _ref.read(businessGatewayProvider).save(data);
    _ref.invalidate(businessSheetProvider);
    return saved;
  }

  /// Guarda dónde está el centro y cómo se le llama, y devuelve cómo ha quedado.
  Future<BranchContact> saveContact(BranchContact contact) async {
    final saved = await _ref.read(businessGatewayProvider).saveContact(contact);
    _ref.invalidate(branchContactProvider);
    return saved;
  }

  /// Pone esa imagen como logo del centro.
  Future<void> saveLogo(Uint8List image) async {
    await _ref.read(businessGatewayProvider).saveLogo(image);
    _ref.invalidate(centerLogoProvider);
  }

  Future<void> removeLogo() async {
    await _ref.read(businessGatewayProvider).removeLogo();
    _ref.invalidate(centerLogoProvider);
  }
}
