import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/pdf/pdf_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/clinical_record.dart';

/// Algo de la ficha a pantalla completa, sobre fondo oscuro: una foto o un documento. Se
/// pide al servidor al abrirlo y no se guarda en la tablet.
class _FullView extends StatelessWidget {
  const _FullView({
    required this.content,
    required this.builder,
    required this.loadError,
    required this.closeTooltip,
    required this.onClose,
  });

  final AsyncValue<Uint8List> content;
  final Widget Function(Uint8List bytes) builder;
  final String loadError;
  final String closeTooltip;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final bytes = content.value;
    return Material(
      color: AppColors.graphite,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (bytes != null)
            builder(bytes)
          else
            Center(
              child: content.hasError
                  ? Text(
                      loadError,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: AppColors.white),
                    )
                  : const CircularProgressIndicator(color: AppColors.white),
            ),
          Positioned(
            left: 24,
            top: 24,
            child: IconButton.filled(
              onPressed: onClose,
              tooltip: closeTooltip,
              iconSize: 24,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.graphiteRaised,
                foregroundColor: AppColors.white,
                minimumSize: const Size(52, 52),
              ),
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      ),
    );
  }
}

/// Una foto de una sesión a pantalla completa. Se amplía con los dedos.
class PhotoFullView extends ConsumerWidget {
  const PhotoFullView({
    required this.photoId,
    required this.onClose,
    super.key,
  });

  final String photoId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _FullView(
      content: ref.watch(sessionPhotoProvider(photoId)),
      builder: (bytes) =>
          InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain)),
      loadError: l10n.clientPhotoLoadError,
      closeTooltip: l10n.clientPhotoClose,
      onClose: onClose,
    );
  }
}

/// Un documento firmado a pantalla completa: su PDF si se firmó en la tablet, o la foto del
/// papel si se firmó en papel.
class DocumentFullView extends ConsumerWidget {
  const DocumentFullView({
    required this.document,
    required this.onClose,
    super.key,
  });

  final SignedDocument document;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pdfView = ref.watch(pdfViewProvider);
    return _FullView(
      content: ref.watch(signedDocumentProvider(document.id)),
      builder: (bytes) => document.onPaper
          ? InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain))
          : pdfView(bytes),
      loadError: l10n.documentLoadError,
      closeTooltip: l10n.documentClose,
      onClose: onClose,
    );
  }
}
