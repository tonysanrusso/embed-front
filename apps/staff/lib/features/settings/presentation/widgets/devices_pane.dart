import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/devices_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/center_devices.dart';
import '../../domain/model/screen_lock.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';
import 'spoken_moment.dart';

/// Cuándo se usó por última vez: «Último uso: hoy, 18:20».
String deviceLastUse(
  AppLocalizations l10n,
  String locale,
  DateTime used,
  DateTime now,
) => l10n.deviceLastUse(spokenMoment(l10n, locale, used, now));

/// El apartado «Dispositivos»: cuándo se bloquean, desde dónde se puede entrar al centro,
/// con su último uso, y quitarle el acceso a uno. Los que ya no lo tienen van aparte. Uno
/// nuevo no se añade desde aquí: se vincula en él mismo.
class DevicesPane extends ConsumerStatefulWidget {
  const DevicesPane({
    required this.screenLock,
    required this.onScreenLockChanged,
    super.key,
  });

  /// Cuándo vuelven las tablets del centro a la pantalla de PIN.
  final ScreenLock screenLock;

  /// Se ha guardado un cambio del bloqueo.
  final VoidCallback onScreenLockChanged;

  @override
  ConsumerState<DevicesPane> createState() => _DevicesPaneState();
}

class _DevicesPaneState extends ConsumerState<DevicesPane> {
  /// Cuántos de los que ya no entran se enseñan de entrada. Con los años son muchos, y
  /// los que importan son los últimos: el que se acaba de desvincular.
  static const _recent = 5;

  /// El dispositivo al que se ha pedido quitar el acceso y falta confirmarlo.
  String? _confirming;

  /// Se han pedido ver también los que perdieron el acceso hace más.
  bool _allUnlinked = false;
  bool _busy = false;
  SettingsFailure? _failure;

  Future<void> _unlink(CenterDevice device) async {
    setState(() {
      _busy = true;
      _failure = null;
      _confirming = null;
    });
    try {
      await ref.read(devicesEditorProvider).unlink(device.id);
      // Hasta que no se ve cómo ha quedado no se deja seguir. Si era este mismo, ya no
      // se puede leer: la sesión se cierra y esta pantalla desaparece.
      await ref.read(centerDevicesProvider.future);
    } on SettingsFailure catch (failure) {
      _failure = device.current ? null : failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final loaded = ref.watch(centerDevicesProvider);
    final failure = _failure;
    final now = DateTime.now();
    final unlinked = loaded.value?.unlinked ?? const <CenterDevice>[];
    final earlier = unlinked.length - _recent;
    String day(DateTime moment) => DateFormat.yMMMd(locale).format(moment);
    String kindName(CenterDevice device) =>
        device.kind == DeviceKind.tablet ? l10n.deviceTablet : l10n.deviceWeb;

    Widget linkedRow(CenterDevice device) {
      final used = device.lastUsedAt;
      final confirming = _confirming == device.id;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(device.name, style: text.titleMedium),
                          StatusTag(
                            l10n.statusWithAccess,
                            tone: StatusTone.positive,
                          ),
                          if (device.current)
                            StatusTag(
                              l10n.deviceCurrent,
                              tone: StatusTone.highlight,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          kindName(device),
                          l10n.deviceSince(day(device.linkedAt)),
                          if (used != null)
                            deviceLastUse(l10n, locale, used, now),
                        ].join(' · '),
                        style: muted,
                      ),
                    ],
                  ),
                ),
                if (!confirming)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _confirming = device.id;
                            _failure = null;
                          }),
                    child: Text(l10n.deviceUnlink),
                  ),
              ],
            ),
            if (confirming) ...[
              const SizedBox(height: 10),
              Material(
                color: device.current ? AppColors.dangerSoft : AppColors.stone,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          device.current
                              ? l10n.deviceUnlinkCurrentConfirm
                              : l10n.deviceUnlinkConfirm,
                          style: text.bodyMedium?.copyWith(
                            color: device.current
                                ? AppColors.danger
                                : AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () => setState(() => _confirming = null),
                        child: Text(l10n.cancel),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => _unlink(device),
                        child: Text(l10n.deviceUnlink),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsDevices, style: text.headlineMedium),
          const SizedBox(height: 18),
          _ScreenLockCard(
            lock: widget.screenLock,
            onChanged: widget.onScreenLockChanged,
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.devicesLinkedCard,
            value: loaded,
            onRetry: () => ref.invalidate(centerDevicesProvider),
            builder: (devices) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.devicesLinkedHint, style: muted),
                const SizedBox(height: 6),
                for (final device in devices.linked) ...[
                  const Divider(height: 1, color: AppColors.line),
                  linkedRow(device),
                ],
                if (failure != null) ...[
                  NoticeBanner(text: settingsFailureText(l10n, failure)),
                  const SizedBox(height: 10),
                ],
                const Divider(height: 1, color: AppColors.line),
                const SizedBox(height: 12),
                Text(l10n.devicesAddHint, style: muted),
              ],
            ),
          ),
          if (unlinked.isNotEmpty) ...[
            const SizedBox(height: 14),
            SettingsFrame(
              title: l10n.devicesUnlinkedCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final device
                      in _allUnlinked ? unlinked : unlinked.take(_recent)) ...[
                    const Divider(height: 1, color: AppColors.line),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                device.name,
                                style: text.titleMedium?.copyWith(
                                  color: AppColors.inkMuted,
                                ),
                              ),
                              StatusTag(
                                l10n.statusWithoutAccess,
                                tone: StatusTone.inactive,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [
                              kindName(device),
                              if (device.unlinkedAt case final since?)
                                l10n.deviceSince(day(since)),
                            ].join(' · '),
                            style: muted,
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (earlier > 0 && !_allUnlinked) ...[
                    const Divider(height: 1, color: AppColors.line),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () => setState(() => _allUnlinked = true),
                        child: Text(l10n.devicesShowEarlier(earlier)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Cuándo vuelven las tablets a la pantalla de PIN. Cada cambio se guarda al tocarlo.
class _ScreenLockCard extends ConsumerStatefulWidget {
  const _ScreenLockCard({required this.lock, required this.onChanged});

  final ScreenLock lock;
  final VoidCallback onChanged;

  @override
  ConsumerState<_ScreenLockCard> createState() => _ScreenLockCardState();
}

class _ScreenLockCardState extends ConsumerState<_ScreenLockCard> {
  /// Lo que se ve: lo que se acaba de elegir mientras se guarda.
  late ScreenLock _shown = widget.lock;
  bool _busy = false;
  SettingsFailure? _failure;

  @override
  void didUpdateWidget(_ScreenLockCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_busy && oldWidget.lock != widget.lock) {
      _shown = widget.lock;
    }
  }

  Future<void> _save(ScreenLock lock) async {
    final before = _shown;
    setState(() {
      _shown = lock;
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(devicesEditorProvider).saveScreenLock(lock);
      widget.onChanged();
    } on SettingsFailure catch (failure) {
      // No se ha guardado: se vuelve a ver lo que había.
      _shown = before;
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final shown = _shown;
    final failure = _failure;
    return SettingsFrame(
      title: l10n.screenLockCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.screenLockHint, style: muted),
          const SizedBox(height: 16),
          Text(
            l10n.screenLockAfter,
            style: text.titleMedium?.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in shown.offered)
                OptionButton(
                  label: l10n.screenLockMinutes(minutes),
                  selected: shown.minutes == minutes,
                  pill: true,
                  onTap: _busy || shown.minutes == minutes
                      ? null
                      : () => _save(shown.copyWith(minutes: minutes)),
                ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.screenLockOnScreenOff,
                      style: text.titleMedium?.copyWith(color: AppColors.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(l10n.screenLockOnScreenOffHint, style: muted),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Switch(
                value: shown.onScreenOff,
                onChanged: _busy
                    ? null
                    : (on) => _save(shown.copyWith(onScreenOff: on)),
              ),
            ],
          ),
          if (failure != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: settingsFailureText(l10n, failure)),
          ],
        ],
      ),
    );
  }
}
