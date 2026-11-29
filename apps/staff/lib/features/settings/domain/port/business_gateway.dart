import 'dart:typed_data';

import '../model/branch_contact.dart';
import '../model/business_data.dart';

/// Los datos del negocio. Las operaciones lanzan `SettingsFailure`.
abstract interface class BusinessGateway {
  /// Los datos del negocio, con lo que el país del centro deja elegir.
  Future<BusinessSheet> sheet();

  /// Guarda los datos y devuelve cómo han quedado.
  Future<BusinessData> save(BusinessData data);

  /// Dónde está el centro y cómo se le llama o se le escribe.
  Future<BranchContact> contact();

  /// Guarda el contacto y devuelve cómo ha quedado.
  Future<BranchContact> saveContact(BranchContact contact);

  /// El logo del centro, tal como está guardado; `null` si no tiene.
  Future<Uint8List?> logo();

  /// Guarda esa imagen, PNG o JPEG, como logo. Sustituye a la que hubiera.
  Future<void> saveLogo(Uint8List image);

  Future<void> removeLogo();
}
