import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';

import 'package:embed_shared/ui/pickers/date_picker.dart';

import '../../../../core/ui/pickers/time_picker.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/resources_editor.dart';
import '../../domain/model/center_resources.dart';
import '../../domain/model/settings_failure.dart';
import 'labeled_button.dart';
import 'schedule_text.dart';
import 'settings_failure_text.dart';

/// Los bloqueos de espacios y de máquinas que quedan por delante, y apuntar uno nuevo: qué
/// se bloquea, desde cuándo y hasta cuándo, con el día y la hora de la sede.
class ResourceBlocksForm extends ConsumerStatefulWidget {
  const ResourceBlocksForm({
    required this.resources,
    required this.blocks,
    super.key,
  });

  final CenterResources resources;
  final ResourceBlocks blocks;

  @override
  ConsumerState<ResourceBlocksForm> createState() => _ResourceBlocksFormState();
}

class _ResourceBlocksFormState extends ConsumerState<ResourceBlocksForm> {
  final _reason = TextEditingController();

  /// Se está apuntando uno.
  bool _adding = false;
  CenterResource? _resource;
  late DateTime _fromDay = widget.blocks.today;
  late DateTime _toDay = widget.blocks.today;
  int _fromMinute = 9 * 60;
  int _toMinute = 20 * 60;
  bool _busy = false;
  SettingsFailure? _failure;

  /// Citas ya reservadas que el último bloqueo deja encima.
  int _affected = 0;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _start() => setState(() {
    _adding = true;
    _resource = null;
    _fromDay = widget.blocks.today;
    _toDay = widget.blocks.today;
    _fromMinute = 9 * 60;
    _toMinute = 20 * 60;
    _reason.clear();
    _failure = null;
    _affected = 0;
  });

  static DateTime _moment(DateTime day, int minute) =>
      DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60);

  /// Lo elegido, tal como se apuntaría; `null` mientras no se diga qué se bloquea.
  ResourceBlockData? get _typed {
    final resource = _resource;
    if (resource == null) {
      return null;
    }
    final reason = _reason.text.trim();
    return ResourceBlockData(
      kind: resource.kind,
      resourceId: resource.id,
      from: _moment(_fromDay, _fromMinute),
      to: _moment(_toDay, _toMinute),
      reason: reason.isEmpty ? null : reason,
    );
  }

  Future<void> _pickDay(String title, {required bool first}) async {
    final picked = await ref.read(datePickerProvider)(
      context,
      title: title,
      initial: first ? _fromDay : _toDay,
      first: first ? widget.blocks.today : _fromDay,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (first) {
        _fromDay = picked;
        // Un bloqueo no acaba antes de empezar.
        if (_toDay.isBefore(picked)) {
          _toDay = picked;
        }
      } else {
        _toDay = picked;
      }
      _failure = null;
    });
  }

  Future<void> _pickTime({required bool first}) async {
    final picked = await ref.read(timePickerProvider)(
      context,
      first ? _fromMinute : _toMinute,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (first) {
        _fromMinute = picked;
      } else {
        _toMinute = picked;
      }
      _failure = null;
    });
  }

  Future<void> _run(Future<int> Function(ResourcesEditor editor) change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _affected = await change(ref.read(resourcesEditorProvider));
      _adding = false;
    } on SettingsFailure catch (failure) {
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
    final locale = Localizations.localeOf(context).toString();
    final all = [...widget.resources.rooms, ...widget.resources.equipment];
    final upcoming = widget.blocks.upcoming;
    final failure = _failure;
    final typed = _typed;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    /// Lo que se quitó ya no tiene nombre que enseñar.
    String nameOf(ResourceBlockData block) =>
        all
            .where((resource) => resource.id == block.resourceId)
            .firstOrNull
            ?.name ??
        (block.kind == ResourceKind.room
            ? l10n.resourceBlockRoomGone
            : l10n.resourceBlockEquipmentGone);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.resourceBlocksHint, style: muted),
        const SizedBox(height: 6),
        for (final block in upcoming) ...[
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 200,
                  child: Text(nameOf(block.data), style: text.titleMedium),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        spanLabel(locale, block.data.from, block.data.to),
                        style: text.bodyLarge?.copyWith(color: AppColors.ink),
                      ),
                      if (block.data.reason case final reason?)
                        Text(reason, style: muted),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _run((editor) async {
                          await editor.unblock(block.id);
                          return 0;
                        }),
                  child: Text(l10n.scheduleDistinctRemove),
                ),
              ],
            ),
          ),
        ],
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        if (!_adding)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              // Sin espacios ni máquinas no hay nada que bloquear.
              onPressed: _busy || all.isEmpty ? null : _start,
              child: Text(l10n.resourceBlockAdd),
            ),
          )
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final resource in all)
                OptionButton(
                  label: resource.name,
                  selected: _resource?.id == resource.id,
                  pill: true,
                  onTap: () => setState(() {
                    _resource = resource;
                    _failure = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LabeledButton(
                label: l10n.scheduleFrom,
                value: dayLabel(locale, _fromDay),
                onPressed: _busy
                    ? null
                    : () => _pickDay(l10n.scheduleFrom, first: true),
              ),
              LabeledButton(
                label: l10n.resourceBlockAt,
                value: clockText(_fromMinute),
                onPressed: _busy ? null : () => _pickTime(first: true),
              ),
              LabeledButton(
                label: l10n.scheduleTo,
                value: dayLabel(locale, _toDay),
                onPressed: _busy
                    ? null
                    : () => _pickDay(l10n.scheduleTo, first: false),
              ),
              LabeledButton(
                label: l10n.resourceBlockAt,
                value: clockText(_toMinute),
                onPressed: _busy ? null : () => _pickTime(first: false),
              ),
            ],
          ),
          if (typed != null && !typed.valid)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.resourceBlockInvalid,
                style: text.bodyMedium?.copyWith(color: AppColors.danger),
              ),
            ),
          const SizedBox(height: 14),
          TextField(
            controller: _reason,
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.scheduleReason,
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _busy ? null : () => setState(() => _adding = false),
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _busy || typed == null || !typed.valid
                    ? null
                    // Se lee al pulsar: el motivo se puede haber escrito lo último.
                    : () => _run((editor) => editor.block(_typed!)),
                child: Text(l10n.resourceBlockConfirm),
              ),
            ],
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        if (_affected > 0) ...[
          const SizedBox(height: 12),
          NoticeBanner(
            text: l10n.resourceBlockAffected(_affected),
            blocking: false,
          ),
        ],
      ],
    );
  }
}
