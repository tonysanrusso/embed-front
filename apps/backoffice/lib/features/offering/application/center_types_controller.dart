import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_type.dart';
import '../domain/port/center_types_gateway.dart';
import 'offered_controller.dart';
import 'offering_ports.dart';

final centerTypesControllerProvider =
    AsyncNotifierProvider.autoDispose<CenterTypesController, List<CenterType>>(
      CenterTypesController.new,
    );

/// Los tipos de centro que la plataforma ofrece.
class CenterTypesController
    extends OfferedController<CenterType, CenterTypeData> {
  @override
  CenterTypesGateway gateway() => ref.read(centerTypesGatewayProvider);

  @override
  CenterTypeData dataOf(CenterType item) => item.data;

  @override
  String nameOf(CenterTypeData data) => data.name;
}
