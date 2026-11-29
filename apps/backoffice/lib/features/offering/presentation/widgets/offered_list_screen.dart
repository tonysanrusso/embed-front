import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Una fila de la lista: cómo se llama, qué se dice de ella y si se ofrece.
class OfferedRow {
  const OfferedRow({
    required this.code,
    required this.title,
    required this.about,
    required this.active,
  });

  final String code;
  final String title;
  final String about;
  final bool active;
}

/// La pantalla de algo que la plataforma ofrece a los centros para que elijan: la lista en
/// el orden en que se ofrece, con flechas para cambiarlo; tocar una fila la abre, y arriba
/// se da de alta una nueva. Lo que se abre se pinta encima, a un lado ([panel]).
class OfferedListScreen extends StatelessWidget {
  const OfferedListScreen({
    required this.title,
    required this.about,
    required this.newLabel,
    required this.emptyText,
    required this.rows,
    required this.failed,
    required this.busy,
    required this.onRetry,
    required this.onNew,
    required this.onOpen,
    required this.onMove,
    this.error,
    this.panel,
    super.key,
  });

  final String title;
  final String about;
  final String newLabel;
  final String emptyText;

  /// `null` mientras no se ha cargado.
  final List<OfferedRow>? rows;

  /// No se ha podido cargar.
  final bool failed;

  /// Se está cambiando el orden: las flechas esperan.
  final bool busy;

  /// Lo que no ha salido al cambiar el orden.
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onNew;
  final ValueChanged<String> onOpen;
  final void Function(String code, {required bool up}) onMove;
  final Widget? panel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final rows = this.rows;
    final error = this.error;
    final panel = this.panel;

    Widget line(int index, OfferedRow row) => DecoratedBox(
      key: ValueKey(row.code),
      decoration: BoxDecoration(
        border: Border(
          top: index == 0
              ? BorderSide.none
              : const BorderSide(color: AppColors.mist),
        ),
      ),
      child: InkWell(
        onTap: () => onOpen(row.code),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  row.title,
                  style: text.titleMedium?.copyWith(
                    color: row.active ? null : AppColors.inkMuted,
                  ),
                ),
              ),
              Expanded(flex: 3, child: Text(row.about, style: muted)),
              SizedBox(
                width: 100,
                child: row.active
                    ? null
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StatusTag(
                          l10n.offeredRetired,
                          tone: StatusTone.inactive,
                        ),
                      ),
              ),
              IconButton(
                tooltip: l10n.offeredUp,
                onPressed: busy || index == 0
                    ? null
                    : () => onMove(row.code, up: true),
                icon: const Icon(Icons.arrow_upward),
              ),
              IconButton(
                tooltip: l10n.offeredDown,
                onPressed: busy || index == rows!.length - 1
                    ? null
                    : () => onMove(row.code, up: false),
                icon: const Icon(Icons.arrow_downward),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ],
          ),
        ),
      ),
    );

    return Stack(
      // Ocupa todo su hueco aunque la lista sea corta: lo que se abre va sobre él, a un lado.
      fit: StackFit.expand,
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.headlineLarge),
                        const SizedBox(height: 6),
                        Text(about, style: muted),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  FilledButton(
                    // Sin la lista no se sabe qué códigos hay ya.
                    onPressed: rows == null ? null : onNew,
                    child: Text(newLabel),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (error != null) ...[
                NoticeBanner(text: error),
                const SizedBox(height: 14),
              ],
              Material(
                color: AppColors.white,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 10,
                  ),
                  child: rows != null
                      ? rows.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(emptyText, style: muted),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final (index, row) in rows.indexed)
                                    line(index, row),
                                ],
                              )
                      : failed
                      ? Row(
                          children: [
                            Expanded(
                              child: Text(l10n.offeredLoadError, style: muted),
                            ),
                            TextButton(
                              onPressed: onRetry,
                              child: Text(l10n.retry),
                            ),
                          ],
                        )
                      : const Padding(
                          padding: EdgeInsets.all(10),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                ),
              ),
            ],
          ),
        ),
        if (panel != null) Positioned.fill(child: panel),
      ],
    );
  }
}

/// «Se ofrece a los centros», con su interruptor y lo que significa retirarlo.
class OfferedSwitch extends StatelessWidget {
  const OfferedSwitch({
    required this.value,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final bool value;

  /// Lo que pasa si se apaga, cuando no es lo de siempre.
  final String? hint;

  /// `null` mientras no se puede cambiar.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.offeredSwitch,
                style: text.bodyLarge?.copyWith(color: AppColors.ink),
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
        Text(
          hint ?? l10n.offeredSwitchHint,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}
