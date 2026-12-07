import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../application/session_state.dart';
import '../domain/model/access_failure.dart';
import '../domain/model/pin_employee.dart';
import 'access_messages.dart';
import 'widgets/brand_panel.dart';
import 'widgets/employee_tile.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../core/ui/widgets/pin_pad.dart';

/// Pantalla de PIN: cada persona toca su nombre y teclea su PIN.
///
/// Es también la pantalla de bloqueo: si la sesión se bloqueó por inactividad, quien la
/// tenía aparece ya elegida. Si en el centro solo una persona tiene PIN, también.
///
/// Sin nombre elegido el teclado se ve en reposo. Si aun así se teclea, la lista de nombres
/// se sacude y el título se ilumina: ahí es donde hay que tocar.
class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({required this.session, super.key});

  final PinRequired session;

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen>
    with SingleTickerProviderStateMixin {
  // Longitud mínima de un PIN en el contrato (PinLoginRequest).
  static const _minPinLength = 4;

  /// El aviso de que falta tocar el nombre: la sacudida de la lista y el brillo del título.
  late final _nudge = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  late String? _selectedId = widget.session.suspended?.id;
  String _pin = '';
  bool _busy = false;
  String? _failure;

  void _select(PinEmployee employee) {
    setState(() {
      _selectedId = employee.id;
      _pin = '';
      _failure = null;
    });
  }

  @override
  void dispose() {
    _nudge.dispose();
    super.dispose();
  }

  void _askForName() {
    HapticFeedback.mediumImpact();
    SemanticsService.sendAnnouncement(
      View.of(context),
      AppLocalizations.of(context).pinChooseName,
      Directionality.of(context),
    );
    _nudge.forward(from: 0);
  }

  void _type(String digit) {
    if (_pin.length < PinPad.maxLength) {
      setState(() => _pin += digit);
    }
  }

  void _erase() {
    if (_pin.isNotEmpty) {
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  Future<void> _enter(String employeeId) => _run(
    () => ref
        .read(sessionControllerProvider.notifier)
        .loginWithPin(employeeId: employeeId, pin: _pin),
  );

  Future<void> _enterAsAdministrator() => _run(
    () => ref.read(sessionControllerProvider.notifier).signInAsAdministrator(),
  );

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await action();
    } on AccessFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = accessFailureText(l10n, failure));
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _pin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final roster = ref.watch(pinRosterProvider);
    final notice = _failure ?? sessionCutText(l10n, widget.session.reason);

    return Scaffold(
      body: Row(
        children: [
          // El centro lo dice la propia pantalla de PIN, también en una tablet en la que
          // aún no ha entrado nadie; mientras llega, el de la sesión que se acaba de bloquear.
          BrandPanel(
            centerName:
                roster.value?.centerName ?? widget.session.center?.tradeName,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(56),
              child: roster.when(
                // Al reintentar se ve que se está volviendo a pedir: si se quedara el
                // aviso, parecería que el botón no hace nada.
                skipLoadingOnRefresh: false,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Sin conexión no es lo mismo que un fallo: lo primero se arregla
                      // mirando la red.
                      Text(
                        error is AccessFailure &&
                                error.reason == AccessFailureReason.unreachable
                            ? l10n.errorUnreachable
                            : l10n.pinEmployeesError,
                        style: text.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => ref.invalidate(pinRosterProvider),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
                data: (roster) {
                  final list = roster.employees;
                  final withPin = list.where((employee) => employee.hasPin);
                  final selected =
                      list
                          .where((employee) => employee.id == _selectedId)
                          .firstOrNull ??
                      (withPin.length == 1 ? withPin.single : null);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.pinWhoAreYou, style: text.labelSmall),
                            const SizedBox(height: 20),
                            Expanded(
                              child: AnimatedBuilder(
                                animation: _nudge,
                                builder: (_, list) => Transform.translate(
                                  offset: Offset(_shake(_nudge.value), 0),
                                  child: list,
                                ),
                                child: ListView.separated(
                                  padding: EdgeInsets.zero,
                                  itemCount: list.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (_, index) => EmployeeTile(
                                    employee: list[index],
                                    selected: list[index].id == selected?.id,
                                    onTap: _busy
                                        ? null
                                        : () => _select(list[index]),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _busy ? null : _enterAsAdministrator,
                              child: Text(l10n.pinAdministratorAccess),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 56),
                      SizedBox(
                        width: 336,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedBuilder(
                              animation: _nudge,
                              builder: (_, _) => Text(
                                selected?.fullName ?? l10n.pinChooseName,
                                style: text.headlineMedium?.copyWith(
                                  color: Color.lerp(
                                    text.headlineMedium?.color,
                                    AppColors.accent,
                                    _glow(_nudge),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Ocupa siempre su línea para que el teclado no salte al
                            // elegir un nombre.
                            Text(
                              selected == null ? '' : l10n.pinEnter,
                              style: text.bodyMedium,
                            ),
                            const SizedBox(height: 24),
                            PinPad(
                              typed: _pin.length,
                              submitLabel: l10n.pinSubmit,
                              idle: selected == null,
                              // Sin nombre, teclear no escribe: dice dónde tocar.
                              onDigit: _busy
                                  ? null
                                  : selected == null
                                  ? (_) => _askForName()
                                  : _type,
                              onBackspace: selected == null || _busy
                                  ? null
                                  : _erase,
                              onSubmit:
                                  selected == null ||
                                      _busy ||
                                      _pin.length < _minPinLength
                                  ? null
                                  : () => _enter(selected.id),
                            ),
                            const SizedBox(height: 20),
                            if (notice != null)
                              NoticeBanner(text: notice)
                            else
                              Text(l10n.pinForgotten, style: text.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cuánto se desplaza la lista en cada momento de la sacudida: unas idas y vueltas que se
/// van apagando.
double _shake(double t) => math.sin(t * math.pi * 6) * 12 * (1 - t);

/// El brillo del título: entero al empezar el aviso y apagándose hasta el final.
double _glow(AnimationController nudge) =>
    nudge.status == AnimationStatus.forward ? 1 - nudge.value : 0;
