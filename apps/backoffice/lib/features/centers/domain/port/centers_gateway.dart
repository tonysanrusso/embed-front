import '../model/center_row.dart';
import '../model/center_status.dart';
import '../model/new_center.dart';

/// Los centros de la plataforma. Las operaciones lanzan `CentersFailure`.
abstract interface class CentersGateway {
  /// Un tramo de la lista: los que están en ese estado (o todos) y cuyo nombre o correo
  /// de quien lo lleva contiene ese texto.
  Future<CentersPage> search({
    required CenterStatus? status,
    required String text,
    required int page,
  });

  /// Los países en los que opera la plataforma, por nombre.
  Future<List<Country>> countries();

  /// Da de alta un centro, en prueba. A quien lo lleva le llega la invitación para entrar.
  Future<void> create(NewCenter center);
}
