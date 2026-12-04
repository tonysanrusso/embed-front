import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import 'nudge.dart';

/// Aviso en línea, dentro de la pantalla. `blocking` es para lo que impide seguir.
///
/// No aparece de golpe: entra con suavidad, y si corta el paso da además un toque de
/// atención, para que se vea aunque se esté mirando a otro sitio. Si cambia lo que dice,
/// vuelve a avisar.
class NoticeBanner extends StatefulWidget {
  const NoticeBanner({required this.text, this.blocking = true, super.key});

  final String text;
  final bool blocking;

  /// Lo que tarda en entrar.
  static const enter = Duration(milliseconds: 260);

  @override
  State<NoticeBanner> createState() => _NoticeBannerState();
}

class _NoticeBannerState extends State<NoticeBanner>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: NoticeBanner.enter,
  );
  late final _shown = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    // Con la pantalla ya pintada: antes no se sabe si se ha pedido menos movimiento.
    WidgetsBinding.instance.addPostFrameCallback((_) => _enter());
  }

  @override
  void didUpdateWidget(NoticeBanner old) {
    super.didUpdateWidget(old);
    if (widget.text != old.text) {
      _enter();
    }
  }

  void _enter() {
    if (!mounted) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.blocking ? AppColors.danger : AppColors.warning;
    return Semantics(
      liveRegion: true,
      child: Nudge(
        // Lo que corta el paso se hace notar; lo que solo avisa, no.
        pulse: widget.blocking ? widget.text : null,
        onAppear: true,
        child: FadeTransition(
          opacity: _shown,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, -0.12),
              end: Offset.zero,
            ).animate(_shown),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
              decoration: BoxDecoration(
                color: widget.blocking
                    ? AppColors.dangerSoft
                    : AppColors.warningSoft,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      widget.blocking
                          ? Icons.error_outline
                          : Icons.info_outline,
                      size: 18,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.text,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500, color: color),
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
