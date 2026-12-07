import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/camera/capture_host.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/agenda_controller.dart';
import '../../application/visit_flow_providers.dart';
import '../../domain/model/agenda_failure.dart';
import '../../domain/model/photo_moment.dart';
import '../../domain/model/visit_step.dart';
import 'skip_step_prompt.dart';

/// Las fotos de la sesión de un servicio en un momento, de antes o de después: las que se
/// van haciendo, cómo hacer otra y cómo omitirlas con motivo.
///
/// Cada foto se envía a la ficha de la clienta en cuanto se hace. Aquí se ven las que la
/// sesión ya tenía guardadas y, detrás, las de esta vez, tal como salieron: no se guardan
/// en la tablet.
class SessionPhotos extends ConsumerStatefulWidget {
  const SessionPhotos({
    required this.appointmentId,
    required this.lineId,
    required this.moment,
    required this.step,
    required this.awaitsAnswer,
    required this.takePhoto,
    super.key,
  });

  final String appointmentId;
  final String lineId;
  final PhotoMoment moment;

  /// El paso de estas fotos en la cita: de él depende si aún se pueden omitir.
  final VisitStep step;

  /// La clienta aún no ha respondido a la autorización de fotos: no se le hacen.
  final bool awaitsAnswer;

  /// Abre la cámara y devuelve la foto, o `null` si se sale sin hacerla.
  final TakePhoto takePhoto;

  @override
  ConsumerState<SessionPhotos> createState() => _SessionPhotosState();
}

class _SessionPhotosState extends ConsumerState<SessionPhotos> {
  /// Las fotos hechas esta vez, ya guardadas en la ficha.
  final _taken = <Uint8List>[];

  bool _busy = false;
  bool _skipping = false;
  AgendaFailure? _failure;

  AgendaController get _controller =>
      ref.read(agendaControllerProvider.notifier);

  Future<void> _shoot() async {
    setState(() => _failure = null);
    final photo = await widget.takePhoto();
    if (photo == null || !mounted) {
      return;
    }
    setState(() => _busy = true);
    final failure = await _controller.addPhoto(
      widget.appointmentId,
      widget.lineId,
      moment: widget.moment,
      photo: photo,
    );
    if (mounted) {
      setState(() {
        _busy = false;
        _failure = failure;
        if (failure == null) {
          _taken.add(photo);
        }
      });
    }
  }

  Future<void> _skip(
    VisitStep step, {
    String? reasonId,
    String? reasonText,
  }) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final failure = await _controller.skipStep(
      widget.appointmentId,
      step.id,
      reasonId: reasonId,
      reasonText: reasonText,
    );
    if (mounted) {
      setState(() {
        _busy = false;
        _skipping = false;
        _failure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final step = widget.step;
    final failure = _failure;
    final skipped = step.status == VisitStepStatus.skipped;
    // Las que ya estaban guardadas al abrir: si no se pueden traer, se sigue sin ellas,
    // que hacer una foto no depende de ver las anteriores.
    final saved =
        ref
            .watch(
              savedSessionPhotosProvider((
                appointmentId: widget.appointmentId,
                lineId: widget.lineId,
                moment: widget.moment,
              )),
            )
            .value ??
        const <Uint8List>[];
    final shown = [...saved, ..._taken];
    final label = Text(
      widget.moment == PhotoMoment.before
          ? l10n.photosBefore
          : l10n.photosAfter,
      style: text.labelSmall,
    );

    if (_skipping) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label,
          const Spacer(),
          SkipStepPrompt(
            steps: [step],
            serviceNames: const {},
            busy: _busy,
            onConfirm: _skip,
            onBack: () => setState(() => _skipping = false),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label,
        const SizedBox(height: 16),
        // Lo de arriba ocupa lo que haya y, si no cabe, se desplaza; omitirlas queda siempre
        // abajo, en su sitio.
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (skipped)
                  Text(l10n.photosSkipped, style: text.bodyLarge)
                else if (widget.awaitsAnswer && shown.isEmpty)
                  Text(l10n.photosAwaitAnswer, style: text.bodyLarge)
                else ...[
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 12.0;
                      final width = (constraints.maxWidth - gap) / 2;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final (index, photo) in shown.indexed)
                            _Thumbnail(
                              photo: photo,
                              label: l10n.photoNumber(index + 1),
                              width: width,
                            ),
                          _ShootTile(
                            label: shown.isEmpty
                                ? l10n.photosTake
                                : l10n.photosTakeAnother,
                            width: width,
                            busy: _busy,
                            onPressed: _busy ? null : _shoot,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.photosNote, style: text.bodySmall),
                ],
                if (failure != null) ...[
                  const SizedBox(height: 12),
                  NoticeBanner(text: _failureText(l10n, failure)),
                ],
              ],
            ),
          ),
        ),
        // Con una foto hecha el paso ya está cumplido: no queda nada que omitir.
        if (step.pending && shown.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _busy ? null : () => setState(() => _skipping = true),
              child: Text(l10n.photosSkip),
            ),
          ),
      ],
    );
  }

  static String _failureText(AppLocalizations l10n, AgendaFailure failure) =>
      switch (failure.reason) {
        AgendaFailureReason.unreachable => l10n.errorUnreachable,
        AgendaFailureReason.outdated => l10n.detailOutdated,
        AgendaFailureReason.photosNotAuthorized => l10n.photosNotAuthorized,
        AgendaFailureReason.centerSuspended => l10n.errorCenterSuspended,
        AgendaFailureReason.alertsPending ||
        AgendaFailureReason.wrongPin ||
        AgendaFailureReason.pinLocked ||
        AgendaFailureReason.unexpected => l10n.photosSaveError,
      };
}

/// Una foto ya hecha, tal como salió.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.photo,
    required this.label,
    required this.width,
  });

  final Uint8List photo;
  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: label,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Stack(
          children: [
            Image.memory(
              photo,
              width: width,
              height: _tileHeight,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00222120), Color(0xB3222120)],
                  ),
                ),
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _tileHeight = 150.0;

/// El hueco de la siguiente foto: tocarlo abre la cámara.
class _ShootTile extends StatelessWidget {
  const _ShootTile({
    required this.label,
    required this.width,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final double width;

  /// Se está guardando la foto recién hecha.
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: _tileHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(8),
          side: const BorderSide(color: AppColors.inkMuted, width: 1.5),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        child: busy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.photo_camera_outlined, size: 28),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15),
                  ),
                ],
              ),
      ),
    );
  }
}
