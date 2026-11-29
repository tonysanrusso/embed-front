import 'offered.dart';

/// Un módulo que un tipo de centro propone a los centros que lo eligen.
enum OfferedModule { clinicalRecord, clinicalPhotos }

/// Lo que se dice de un tipo de centro: cómo se llama, qué módulos propone y si se ofrece.
class CenterTypeData {
  const CenterTypeData({
    required this.name,
    this.modules = const {},
    this.active = true,
  });

  final String name;

  /// Lo que recibe encendido el centro que lo elige, salvo que la plataforma ya haya
  /// decidido sobre ello.
  final Set<OfferedModule> modules;
  final bool active;

  bool get valid => name.trim().isNotEmpty;
}

/// A qué se dedica un centro, de lo que la plataforma ofrece para elegir.
class CenterType implements Offered {
  const CenterType({
    required this.code,
    required this.order,
    required this.data,
  });

  @override
  final String code;
  @override
  final int order;
  final CenterTypeData data;

  @override
  bool get active => data.active;
}
