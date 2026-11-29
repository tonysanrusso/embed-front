import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/clinical_record.dart';

/// Las fotos de las sesiones de una clienta, por visita: las de antes y las de después una
/// al lado de la otra, para compararlas. Tocar una la abre a pantalla completa.
///
/// Las fotos se piden al servidor al verlas y no se guardan en la tablet.
class ClientPhotosView extends ConsumerWidget {
  const ClientPhotosView({
    required this.clientId,
    required this.onOpen,
    super.key,
  });

  final String clientId;

  /// Abre esa foto a pantalla completa.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final record = ref.watch(clinicalRecordProvider(clientId));
    final loaded = record.value;
    if (loaded == null) {
      return Center(
        child: record.hasError
            ? Text(l10n.clientBlockError, style: text.bodyLarge)
            : const CircularProgressIndicator(),
      );
    }
    final visits = loaded.photoVisits;
    if (visits.isEmpty) {
      return Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
          child: Text(
            l10n.clientPhotosNone,
            style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      children: [
        for (final visit in visits)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    // Con su hora: en un mismo día puede haber más de una visita.
                    '${DateFormat.yMMMMd(locale).format(visit.day)} · '
                    '${clockText(visit.day.hour * 60 + visit.day.minute)}',
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Moment(
                          label: l10n.photosBefore,
                          photos: visit.before,
                          onOpen: onOpen,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _Moment(
                          label: l10n.photosAfter,
                          photos: visit.after,
                          onOpen: onOpen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Las fotos de un momento de la visita, o que no se hicieron.
class _Moment extends StatelessWidget {
  const _Moment({
    required this.label,
    required this.photos,
    required this.onOpen,
  });

  final String label;
  final List<SessionPhoto> photos;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.labelSmall),
        const SizedBox(height: 8),
        if (photos.isEmpty)
          Text(
            l10n.clientPhotosNoneThen,
            style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (index, photo) in photos.indexed)
                _Thumbnail(
                  photoId: photo.id,
                  label: l10n.photoNumber(index + 1),
                  onOpen: () => onOpen(photo.id),
                ),
            ],
          ),
      ],
    );
  }
}

/// Una foto en pequeño: tocarla la abre.
class _Thumbnail extends ConsumerWidget {
  const _Thumbnail({
    required this.photoId,
    required this.label,
    required this.onOpen,
  });

  static const _width = 150.0;
  static const _height = 112.0;

  final String photoId;
  final String label;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(sessionPhotoProvider(photoId));
    final bytes = photo.value;
    return Semantics(
      button: true,
      image: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: AppColors.stone,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: bytes == null ? null : onOpen,
          child: SizedBox(
            width: _width,
            height: _height,
            child: bytes != null
                ? Ink.image(image: MemoryImage(bytes), fit: BoxFit.cover)
                : Center(
                    child: photo.hasError
                        ? const Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.inkMuted,
                          )
                        : const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                  ),
          ),
        ),
      ),
    );
  }
}
