import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/camera/capture_host.dart';
import '../../../core/ui/widgets/flow_top_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../application/visit_flow_providers.dart';
import '../domain/model/appointment_service.dart';
import '../domain/model/photo_moment.dart';
import 'widgets/session_photos.dart';

/// Las fotos de antes de un servicio: se hacen con la clienta ya en cabina, antes de
/// empezar o nada más empezar. Las de después van con el final del servicio.
class SessionPhotosFlow extends ConsumerWidget {
  const SessionPhotosFlow({
    required this.appointmentId,
    required this.service,
    required this.about,
    required this.onClose,
    super.key,
  });

  final String appointmentId;
  final AppointmentService service;

  /// De quién es la cita, para la barra superior.
  final String about;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final flow = ref.watch(visitFlowProvider(appointmentId));
    final step = flow.value?.photosStep(service.lineId, PhotoMoment.before);
    return CaptureHost(
      builder: (context, takePhoto) => Material(
        color: AppColors.stone,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FlowTopBar(
              icon: Icons.arrow_back,
              tooltip: l10n.finishBack,
              onPressed: onClose,
              title: l10n.photosBeforeTitle(service.serviceName),
              about: about,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: step == null
                              ? Center(
                                  child: flow.hasError
                                      ? Text(
                                          l10n.flowLoadError,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge,
                                        )
                                      : const CircularProgressIndicator(),
                                )
                              : SessionPhotos(
                                  appointmentId: appointmentId,
                                  lineId: service.lineId,
                                  moment: PhotoMoment.before,
                                  step: step,
                                  awaitsAnswer: flow.value!.photosAwaitAnswer,
                                  takePhoto: takePhoto,
                                ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton(
                            onPressed: onClose,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 64),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                            ),
                            child: Text(l10n.photosDone),
                          ),
                        ),
                      ],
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
