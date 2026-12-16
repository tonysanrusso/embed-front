import 'dart:async';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/today.dart';
import '../../../l10n/app_localizations.dart';
import '../application/centers_list_controller.dart';
import '../domain/model/center_status.dart';
import 'center_detail_view.dart';
import 'widgets/center_status_tag.dart';
import 'widgets/center_until.dart';
import 'widgets/centers_failure_text.dart';
import 'widgets/new_center_panel.dart';

/// Los centros de la plataforma: quién necesita atención, de un vistazo. Se filtra por
/// estado, se busca por nombre o por el correo de quien lo lleva, se da de alta uno nuevo,
/// y tocando una fila se abre ese centro por dentro.
class CentersScreen extends ConsumerStatefulWidget {
  const CentersScreen({required this.superadmin, super.key});

  /// Quien mira es superadmin: dentro de un centro puede cambiar su estado, sus módulos y
  /// el acceso de quien lo administra.
  final bool superadmin;

  @override
  ConsumerState<CentersScreen> createState() => _CentersScreenState();
}

class _CentersScreenState extends ConsumerState<CentersScreen> {
  /// Lo que se espera a que se deje de escribir antes de buscar.
  static const _searchDelay = Duration(milliseconds: 350);

  Timer? _pending;
  bool _creating = false;

  /// El centro que se está viendo por dentro; `null` en la lista.
  String? _openId;

  /// El correo al que ha ido la invitación del centro que se acaba de dar de alta.
  String? _invited;

  /// Cómo se llamaba el centro que se acaba de eliminar.
  String? _deleted;

  @override
  void dispose() {
    _pending?.cancel();
    super.dispose();
  }

  void _search(String text) {
    _pending?.cancel();
    _pending = Timer(
      _searchDelay,
      () => ref.read(centersListControllerProvider.notifier).search(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final state = ref.watch(centersListControllerProvider);
    final controller = ref.read(centersListControllerProvider.notifier);
    final today = ref.watch(todayProvider);
    final failure = state.failure;
    final invited = _invited;
    final deleted = _deleted;
    final openId = _openId;
    final dates = DateFormat.yMMMd(locale);

    Widget header(String label, int flex) => Expanded(
      flex: flex,
      child: Text(
        label,
        style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );

    return Stack(
      // Ocupa todo su hueco aunque la lista sea corta: el alta se abre sobre él, a un lado.
      fit: StackFit.expand,
      children: [
        // Con un centro abierto la lista sigue ahí, como estaba, para volver a ella.
        Offstage(
          offstage: openId != null,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.sectionCenters,
                        style: text.headlineLarge,
                      ),
                    ),
                    FilledButton(
                      onPressed: () => setState(() {
                        _creating = true;
                        _invited = null;
                        _deleted = null;
                      }),
                      child: Text(l10n.centerNew),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (invited != null) ...[
                  NoticeBanner(
                    text: l10n.centerCreated(invited),
                    blocking: false,
                  ),
                  const SizedBox(height: 14),
                ],
                if (deleted != null) ...[
                  NoticeBanner(
                    text: l10n.centerDeleted(deleted),
                    blocking: false,
                  ),
                  const SizedBox(height: 14),
                ],
                TextField(
                  onChanged: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: l10n.centersSearch,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OptionButton(
                      pill: true,
                      label: l10n.centersAll,
                      selected: state.status == null,
                      onTap: () => controller.show(null),
                    ),
                    for (final status in CenterStatus.values)
                      OptionButton(
                        pill: true,
                        label: switch (status) {
                          CenterStatus.trial => l10n.centersTrial,
                          CenterStatus.active => l10n.centersActive,
                          CenterStatus.suspended => l10n.centersSuspended,
                          CenterStatus.blocked => l10n.centersBlocked,
                        },
                        selected: state.status == status,
                        onTap: () => controller.show(status),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Material(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            header(l10n.centersColumnCenter, 3),
                            header(l10n.centersColumnStatus, 2),
                            header(l10n.centersColumnUntil, 3),
                            header(l10n.centersColumnOwner, 3),
                            // El hueco de la flecha de cada fila.
                            const SizedBox(width: 24),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final row in state.rows)
                          DecoratedBox(
                            key: ValueKey(row.id),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: AppColors.line),
                              ),
                            ),
                            child: InkWell(
                              onTap: () => setState(() {
                                _openId = row.id;
                                _invited = null;
                                _deleted = null;
                              }),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        row.tradeName,
                                        style: text.titleMedium,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: centerStatusTag(
                                          l10n,
                                          row.status,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: CenterUntil(
                                        center: row,
                                        today: today,
                                        dates: dates,
                                        style: text.bodyMedium?.copyWith(
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(switch (row.ownerName) {
                                        null => row.ownerEmail,
                                        final name => l10n.centersOwner(
                                          name,
                                          row.ownerEmail,
                                        ),
                                      }, style: muted),
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: AppColors.inkMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        const Divider(height: 1, color: AppColors.line),
                        const SizedBox(height: 8),
                        if (failure != null)
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  centersFailureText(
                                    l10n,
                                    failure,
                                    fallback: l10n.centersLoadError,
                                  ),
                                  style: muted,
                                ),
                              ),
                              TextButton(
                                onPressed: state.rows.isEmpty
                                    ? controller.reload
                                    : controller.more,
                                child: Text(l10n.retry),
                              ),
                            ],
                          )
                        else if (state.loading)
                          const Padding(
                            padding: EdgeInsets.all(10),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (state.rows.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              state.text.isEmpty && state.status == null
                                  ? l10n.centersNone
                                  : l10n.centersNoneFound,
                              style: muted,
                            ),
                          )
                        else if (state.hasMore)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton(
                              onPressed: controller.more,
                              child: Text(l10n.centersMore),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              l10n.centersCount(state.rows.length),
                              style: muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (openId != null)
          Positioned.fill(
            child: CenterDetailView(
              key: ValueKey(openId),
              centerId: openId,
              superadmin: widget.superadmin,
              onBack: () => setState(() => _openId = null),
              onDeleted: (name) => setState(() {
                _openId = null;
                _deleted = name;
              }),
            ),
          )
        else if (_creating)
          Positioned.fill(
            child: NewCenterPanel(
              onClose: () => setState(() => _creating = false),
              onCreated: (email) => setState(() {
                _creating = false;
                _invited = email;
                _deleted = null;
              }),
            ),
          ),
      ],
    );
  }
}
