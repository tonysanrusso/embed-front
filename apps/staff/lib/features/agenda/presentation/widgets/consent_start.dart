import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/widgets/pin_pad.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/appointment_service.dart';
import '../../domain/model/client_alerts.dart';

/// Inicio de un servicio con consentimiento: la profesional revisa las alertas de la
/// clienta, si las tiene, y confirma con su PIN, que equivale a su firma en el documento.
///
/// Ocupa el centro de la pantalla, sobre la agenda y el detalle de la cita.
class ConsentStart extends StatefulWidget {
  const ConsentStart({
    required this.service,
    required this.clientName,
    required this.alerts,
    required this.busy,
    required this.failure,
    required this.onStart,
    required this.onCancel,
    super.key,
  });

  final AppointmentService service;
  final String clientName;

  /// Las alertas de la clienta; `null` si no tiene ninguna.
  final ClientAlerts? alerts;

  /// Se está iniciando el servicio.
  final bool busy;

  /// Por qué no ha empezado en el último intento, ya escrito; `null` si no ha fallado.
  final String? failure;

  /// Se ha tecleado el PIN: empieza el servicio con él.
  final ValueChanged<String> onStart;
  final VoidCallback onCancel;

  @override
  State<ConsentStart> createState() => _ConsentStartState();
}

class _ConsentStartState extends State<ConsentStart> {
  // Un PIN tiene de cuatro a seis dígitos.
  static const _minLength = 4;

  String _pin = '';

  /// Las alertas se han revisado. Sin alertas no hay nada que marcar.
  late bool _reviewed = widget.alerts == null;

  @override
  void didUpdateWidget(ConsentStart oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Tras un PIN que no vale se empieza a teclear de nuevo.
    if (widget.failure != null && oldWidget.failure != widget.failure) {
      _pin = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final alerts = widget.alerts;
    final failure = widget.failure;
    final service = widget.service;
    final ready = !widget.busy && _reviewed;

    // Tapa la agenda y el detalle: mientras se pide el PIN no se toca nada más.
    return ColoredBox(
      color: const Color(0x99222120),
      child: Center(
        child: Material(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(28)),
          child: Container(
            width: 960,
            padding: const EdgeInsets.fromLTRB(40, 36, 40, 36),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.consentStartLabel, style: text.labelSmall),
                        const SizedBox(height: 4),
                        Text(service.serviceName, style: text.headlineMedium),
                        const SizedBox(height: 4),
                        Text(widget.clientName, style: text.bodyLarge),
                        if (alerts != null) ...[
                          const SizedBox(height: 18),
                          Semantics(
                            liveRegion: true,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: const BoxDecoration(
                                color: AppColors.dangerSoft,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(18),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.alertsTitle,
                                    style: text.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                  for (final alert in alerts.descriptions) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      alert,
                                      style: text.bodyLarge?.copyWith(
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ],
                                  // Sin permiso clínico sabe que existen, no lo que dicen.
                                  if (!alerts.readable) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      l10n.alertsHiddenOwn,
                                      style: text.bodyLarge?.copyWith(
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          CheckboxListTile(
                            value: _reviewed,
                            onChanged: widget.busy
                                ? null
                                : (value) => setState(
                                    () => _reviewed = value ?? false,
                                  ),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              alerts.readable
                                  ? l10n.alertsReviewed
                                  : l10n.alertsConsulted,
                              style: text.titleMedium?.copyWith(fontSize: 16),
                            ),
                          ),
                        ],
                        const Spacer(),
                        StatusTag(
                          l10n.consentSigned,
                          tone: StatusTone.positive,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 40),
                  SizedBox(
                    width: 320,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.consentPinTitle(
                            service.professionalName.split(' ').first,
                          ),
                          style: text.titleMedium?.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.consentPinBody, style: text.bodyMedium),
                        const SizedBox(height: 16),
                        if (failure != null) ...[
                          NoticeBanner(text: failure),
                          const SizedBox(height: 12),
                        ],
                        PinPad(
                          typed: _pin.length,
                          submitLabel: l10n.serviceStartShort,
                          onDigit: !ready || _pin.length >= PinPad.maxLength
                              ? null
                              : (digit) => setState(() => _pin += digit),
                          onBackspace: !ready || _pin.isEmpty
                              ? null
                              : () => setState(
                                  () =>
                                      _pin = _pin.substring(0, _pin.length - 1),
                                ),
                          onSubmit: ready && _pin.length >= _minLength
                              ? () => widget.onStart(_pin)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: widget.busy ? null : widget.onCancel,
                          child: Text(l10n.cancel),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
