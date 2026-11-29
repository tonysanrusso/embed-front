import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// La cámara de la tablet dentro de la app: se ve lo que enfoca, se dispara, se revisa la
/// foto y se usa o se repite.
///
/// La foto solo existe en memoria: el archivo temporal que deja la cámara se borra en
/// cuanto se lee, así que no llega a la galería ni queda en la tablet.
class CameraCaptureView extends StatefulWidget {
  const CameraCaptureView({
    required this.onTaken,
    required this.onCancel,
    super.key,
  });

  /// Se ha elegido usar la foto: la imagen, en JPEG.
  final ValueChanged<Uint8List> onTaken;
  final VoidCallback onCancel;

  @override
  State<CameraCaptureView> createState() => _CameraCaptureViewState();
}

/// Por qué no hay cámara que enseñar.
enum _Problem { denied, missing, failed }

class _CameraCaptureViewState extends State<CameraCaptureView>
    with WidgetsBindingObserver {
  CameraController? _controller;
  _Problem? _problem;

  /// La cámara se está abriendo. Mientras dura no se abre otra vez: el diálogo de permiso
  /// del sistema hace que la app pase por «inactiva» y «reanudada» a mitad de la apertura.
  bool _opening = false;

  /// La foto recién hecha, a la espera de usarla o repetirla.
  Uint8List? _shot;
  bool _shooting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller?.dispose());
    super.dispose();
  }

  /// La cámara es un recurso del sistema: se suelta al dejar la app y se vuelve a abrir al
  /// volver, como pide el plugin.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final controller = _controller;
      _controller = null;
      unawaited(controller?.dispose());
    } else if (state == AppLifecycleState.resumed &&
        _controller == null &&
        !_opening) {
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    if (_opening) {
      return;
    }
    _opening = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _show(problem: _Problem.missing);
        return;
      }
      // La trasera, que es con la que se fotografía a la clienta o un papel.
      final camera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.veryHigh,
        // Solo fotos: la app no graba sonido ni pide el micrófono.
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _problem = null;
      });
    } on CameraException catch (error) {
      // Queda en el registro del dispositivo: sin el código no hay forma de saber qué pasó.
      debugPrint('Cámara: ${error.code} ${error.description}');
      _show(
        problem: error.code.startsWith('CameraAccess')
            ? _Problem.denied
            : _Problem.failed,
      );
    } finally {
      _opening = false;
    }
  }

  void _show({required _Problem problem}) {
    if (mounted) {
      setState(() => _problem = problem);
    }
  }

  Future<void> _shoot() async {
    final controller = _controller;
    if (controller == null || _shooting) {
      return;
    }
    setState(() => _shooting = true);
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      // Ya está en memoria: el archivo temporal no se deja en la tablet.
      await _discard(file);
      if (mounted) {
        setState(() => _shot = bytes);
      }
    } on CameraException {
      _show(problem: _Problem.failed);
    } finally {
      if (mounted) {
        setState(() => _shooting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = _controller;
    final problem = _problem;
    final shot = _shot;
    return Material(
      color: AppColors.graphite,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Lo que la cámara enfoca, o la foto recién hecha.
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (shot != null)
                  Image.memory(shot, fit: BoxFit.contain, gaplessPlayback: true)
                else if (problem != null)
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Text(
                        switch (problem) {
                          _Problem.denied => l10n.cameraDenied,
                          _Problem.missing => l10n.cameraMissing,
                          _Problem.failed => l10n.cameraFailed,
                        },
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AppColors.white,
                              fontSize: 24,
                              height: 1.35,
                            ),
                      ),
                    ),
                  )
                else if (controller != null)
                  Center(child: CameraPreview(controller))
                else
                  const Center(
                    child: CircularProgressIndicator(color: AppColors.white),
                  ),
                Positioned(
                  left: 24,
                  top: 24,
                  child: IconButton.filled(
                    onPressed: widget.onCancel,
                    tooltip: l10n.cameraClose,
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
          ),
          // Los mandos van en su propia franja, fuera de la imagen: sobre la foto de un
          // papel blanco no se leerían.
          Container(
            width: 280,
            color: AppColors.graphite,
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                if (shot != null) ...[
                  FilledButton(
                    onPressed: () => widget.onTaken(shot),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.ink,
                      minimumSize: const Size(0, 64),
                    ),
                    child: Text(l10n.cameraUse),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => setState(() => _shot = null),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: AppColors.white,
                        width: 1.5,
                      ),
                      foregroundColor: AppColors.white,
                    ),
                    child: Text(l10n.cameraRetake),
                  ),
                ] else if (problem == null)
                  Center(
                    child: _Shutter(
                      label: l10n.cameraShoot,
                      onPressed: controller == null || _shooting
                          ? null
                          : _shoot,
                    ),
                  ),
                const Spacer(),
                Text(
                  l10n.cameraPrivacy,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.onGraphiteMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Borra el archivo temporal que deja la cámara al disparar.
  static Future<void> _discard(XFile file) async {
    // En la web la foto es un objeto en memoria del navegador: no hay archivo.
    if (kIsWeb) {
      return;
    }
    try {
      await File(file.path).delete();
    } on FileSystemException {
      // Si el sistema ya lo ha quitado, no queda nada que borrar.
    }
  }
}

/// El disparador: un círculo grande en la franja de la derecha, donde cae el pulgar con la
/// tablet en horizontal.
class _Shutter extends StatelessWidget {
  const _Shutter({required this.label, required this.onPressed});

  final String label;

  /// `null` mientras la cámara se abre o se está haciendo la foto.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: onPressed == null ? AppColors.inkMuted : AppColors.white,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.onGraphiteMuted, width: 4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: const SizedBox(width: 88, height: 88),
        ),
      ),
    );
  }
}
