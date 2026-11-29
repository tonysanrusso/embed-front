import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../application/session_controller.dart';
import '../application/session_state.dart';
import '../domain/model/own_center.dart';
import '../domain/model/session_employee.dart';
import 'center_blocked_screen.dart';
import 'link_device_screen.dart';
import 'pin_screen.dart';
import 'update_required_screen.dart';

/// Construye la app de quien tiene la sesión. `locked` indica que la sesión está bloqueada
/// y la pantalla de PIN la tapa.
typedef SessionAppBuilder = Widget Function(
  SessionEmployee employee,
  OwnCenter center,
  bool locked,
);

/// Decide qué se ve según el estado del acceso.
///
/// Mientras una sesión está bloqueada por inactividad, la app sigue montada debajo de la
/// pantalla de PIN: si entra la misma persona, vuelve a donde estaba con lo que tenía
/// escrito. Si entra otra, se le monta una app nueva.
class SessionGate extends ConsumerWidget {
  const SessionGate({required this.appBuilder, super.key});

  final SessionAppBuilder appBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionControllerProvider);
    final (employee, center) = switch (state) {
      SessionOpen(:final employee, :final center) => (employee, center),
      PinRequired(:final suspended, :final center) => (suspended, center),
      _ => (null, null),
    };
    final locked = state is! SessionOpen;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (employee != null && center != null)
          KeyedSubtree(
            key: ValueKey(employee.id),
            child: Offstage(
              offstage: locked,
              child: appBuilder(employee, center, locked),
            ),
          ),
        switch (state) {
          SessionStarting() => const ColoredBox(
            color: AppColors.graphite,
            child: SizedBox.expand(),
          ),
          UpdateRequired() => const UpdateRequiredScreen(),
          DeviceUnlinked(:final unlinkedByCenter) => LinkDeviceScreen(
            unlinkedByCenter: unlinkedByCenter,
          ),
          PinRequired() => PinScreen(session: state),
          CenterBlocked() => const CenterBlockedScreen(),
          SessionOpen() => const SizedBox.shrink(),
        },
      ],
    );
  }
}
