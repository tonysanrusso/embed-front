import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/camera/capture_host.dart';
import '../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../l10n/app_localizations.dart';
import '../application/agenda_controller.dart';
import '../domain/model/agenda_failure.dart';
import '../domain/model/appointment_service.dart';

/// El consentimiento de un servicio firmado en papel: se fotografía el documento y la foto
/// queda en la cita como su consentimiento. Es el plan B de la firma en la tablet.
///
/// Si la clienta es menor de edad, el servidor pide además quién ha firmado con ella; su
/// firma va en el propio papel.
class PaperConsentFlow extends StatelessWidget {
  const PaperConsentFlow({
    required this.appointmentId,
    required this.service,
    required this.about,
    required this.onClose,
    required this.onDone,
    super.key,
  });

  final String appointmentId;
  final AppointmentService service;

  /// De quién es la cita, para la barra superior.
  final String about;
  final VoidCallback onClose;

  /// El consentimiento ha quedado guardado.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return CaptureHost(
      builder: (context, takePhoto) => _PaperConsent(
        appointmentId: appointmentId,
        service: service,
        about: about,
        takePhoto: takePhoto,
        onClose: onClose,
        onDone: onDone,
      ),
    );
  }
}

class _PaperConsent extends ConsumerStatefulWidget {
  const _PaperConsent({
    required this.appointmentId,
    required this.service,
    required this.about,
    required this.takePhoto,
    required this.onClose,
    required this.onDone,
  });

  final String appointmentId;
  final AppointmentService service;
  final String about;
  final TakePhoto takePhoto;
  final VoidCallback onClose;
  final VoidCallback onDone;

  @override
  ConsumerState<_PaperConsent> createState() => _PaperConsentState();
}

class _PaperConsentState extends ConsumerState<_PaperConsent> {
  final _name = TextEditingController();
  final _document = TextEditingController();

  /// La foto del documento, ya hecha.
  Uint8List? _photo;
  bool _busy = false;

  /// La clienta es menor de edad: hay que decir quién ha firmado con ella.
  bool _guardianAsked = false;
  AgendaFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    _document.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    final photo = await widget.takePhoto();
    if (photo == null || !mounted) {
      return;
    }
    setState(() => _photo = photo);
    await _save();
  }

  Future<void> _save() async {
    final photo = _photo;
    if (photo == null) {
      return;
    }
    setState(() {
      _busy = true;
      _failure = null;
    });
    final name = _name.text.trim();
    final document = _document.text.trim();
    // Al guardarlo la cita se pone al día y esta pantalla puede cerrarse antes de que la
    // acción vuelva: el aviso no depende de que siga montada.
    final onDone = widget.onDone;
    final failure = await ref
        .read(agendaControllerProvider.notifier)
        .registerPaperConsent(
          widget.appointmentId,
          widget.service.lineId,
          photo: photo,
          guardianName: _guardianAsked ? name : null,
          guardianDocument: _guardianAsked ? document : null,
        );
    if (failure == null) {
      onDone();
      return;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        // La primera vez que el servidor dice que es menor no es un fallo: es la pregunta.
        if (failure.reason == AgendaFailureReason.guardianRequired &&
            !_guardianAsked) {
          _guardianAsked = true;
        } else {
          _failure = failure;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final photo = _photo;
    final failure = _failure;
    final guardianReady =
        _name.text.trim().isNotEmpty && _document.text.trim().isNotEmpty;
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.arrow_back,
            tooltip: l10n.finishBack,
            onPressed: widget.onClose,
            title: l10n.paperTitle(widget.service.serviceName),
            about: widget.about,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 460,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            photo == null ? l10n.paperIntro : l10n.paperTaken,
                            style: text.headlineMedium?.copyWith(height: 1.3),
                          ),
                          const SizedBox(height: 12),
                          Text(l10n.paperBody, style: text.bodyLarge),
                          if (_guardianAsked) ...[
                            const SizedBox(height: 24),
                            NoticeBanner(
                              text: l10n.paperGuardian,
                              blocking: false,
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _name,
                              enabled: !_busy,
                              maxLength: 200,
                              textCapitalization: TextCapitalization.words,
                              // El botón se enciende con los dos datos.
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: l10n.clientGuardianName,
                                counterText: '',
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _document,
                              enabled: !_busy,
                              maxLength: 40,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: l10n.clientGuardianDocument,
                                counterText: '',
                              ),
                            ),
                          ],
                          if (failure != null) ...[
                            const SizedBox(height: 16),
                            NoticeBanner(text: _failureText(l10n, failure)),
                          ],
                          const SizedBox(height: 24),
                          if (photo == null)
                            FilledButton.icon(
                              onPressed: _busy ? null : _shoot,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 64),
                              ),
                              icon: const Icon(Icons.photo_camera_outlined),
                              label: Text(l10n.paperShoot),
                            )
                          else ...[
                            FilledButton(
                              onPressed:
                                  _busy || (_guardianAsked && !guardianReady)
                                  ? null
                                  : _save,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 64),
                              ),
                              child: Text(
                                _busy ? l10n.paperSaving : l10n.paperSave,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _busy ? null : _shoot,
                              child: Text(l10n.paperRetake),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                  Expanded(
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                      ),
                      child: photo == null
                          ? Center(
                              child: Text(
                                l10n.paperEmpty,
                                style: text.bodyLarge,
                              ),
                            )
                          : Image.memory(
                              photo,
                              fit: BoxFit.contain,
                              gaplessPlayback: true,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _failureText(AppLocalizations l10n, AgendaFailure failure) =>
      switch (failure.reason) {
        AgendaFailureReason.unreachable => l10n.errorUnreachable,
        AgendaFailureReason.outdated => l10n.detailOutdated,
        AgendaFailureReason.centerSuspended => l10n.errorCenterSuspended,
        AgendaFailureReason.guardianRequired => l10n.paperGuardian,
        AgendaFailureReason.alertsPending ||
        AgendaFailureReason.wrongPin ||
        AgendaFailureReason.pinLocked ||
        AgendaFailureReason.photosNotAuthorized ||
        AgendaFailureReason.unexpected => l10n.paperError,
      };
}
