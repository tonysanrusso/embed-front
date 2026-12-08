import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/client_editor.dart';
import '../../domain/model/client_attendance.dart';
import '../../domain/model/clients_failure.dart';
import 'clients_failure_text.dart';

/// Sus faltas: cuántas, si por ellas su próxima cita pide adelanto, y cada una con su
/// día. Una administradora puede justificar una, con su motivo: sigue en el historial,
/// pero deja de contar.
class ClientAttendanceBlock extends ConsumerStatefulWidget {
  const ClientAttendanceBlock({
    required this.clientId,
    required this.attendance,
    required this.canJustify,
    super.key,
  });

  final String clientId;
  final ClientAttendance attendance;
  final bool canJustify;

  @override
  ConsumerState<ClientAttendanceBlock> createState() =>
      _ClientAttendanceBlockState();
}

class _ClientAttendanceBlockState extends ConsumerState<ClientAttendanceBlock> {
  /// Cuántas se enseñan de entrada: las que importan son las últimas.
  static const _recent = 3;

  /// La falta que se está justificando.
  String? _justifyingId;
  final _reason = TextEditingController();
  bool _allShown = false;
  bool _busy = false;
  ClientsFailure? _failure;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _justify(AttendanceIncident incident) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(clientEditorProvider)
          .justifyIncident(widget.clientId, incident.id, _reason.text.trim());
      _justifyingId = null;
    } on ClientsFailure catch (failure) {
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
    final locale = Localizations.localeOf(context).toLanguageTag();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final attendance = widget.attendance;
    final incidents = attendance.incidents;
    final failure = _failure;
    String day(AttendanceIncident incident) =>
        DateFormat.yMMMd(locale).format(incident.day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.clientFaults(attendance.total), style: text.bodyLarge),
        if (attendance.depositRequired) ...[
          const SizedBox(height: 4),
          Text(
            l10n.clientDepositRequired,
            style: text.bodyMedium?.copyWith(color: AppColors.warning),
          ),
        ],
        for (final incident
            in _allShown ? incidents : incidents.take(_recent)) ...[
          const Divider(height: 20, color: AppColors.line),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // La que cuenta lleva su tipo en la etiqueta; la justificada ya no
                    // cuenta, y su tipo queda apagado junto al día, con el motivo debajo.
                    if (incident.justification case final reason?) ...[
                      Text(
                        l10n.faultOn(
                          incident.noShow ? l10n.faultNoShow : l10n.faultLate,
                          day(incident),
                        ),
                        style: text.titleMedium?.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                      if (reason.isNotEmpty) Text(reason, style: muted),
                    ] else
                      Text(day(incident), style: text.titleMedium),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              switch ((incident.justification, incident.noShow)) {
                (_?, _) => StatusTag(
                  l10n.faultJustified,
                  tone: StatusTone.inactive,
                ),
                (null, true) => StatusTag(
                  l10n.faultNoShow,
                  tone: StatusTone.critical,
                ),
                (null, false) => StatusTag(
                  l10n.faultLate,
                  tone: StatusTone.attention,
                ),
              },
              if (widget.canJustify &&
                  incident.justification == null &&
                  _justifyingId != incident.id) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _justifyingId = incident.id;
                          _reason.clear();
                          _failure = null;
                        }),
                  child: Text(l10n.faultJustify),
                ),
              ],
            ],
          ),
          if (_justifyingId == incident.id) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _reason,
              onChanged: (_) => setState(() {}),
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.faultReason,
                helperText: l10n.faultReasonHint,
                counterText: '',
              ),
            ),
            if (failure != null) ...[
              const SizedBox(height: 8),
              NoticeBanner(
                text: clientsFailureText(
                  l10n,
                  failure,
                  fallback: l10n.faultJustifyError,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() => _justifyingId = null),
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _busy || _reason.text.trim().isEmpty
                      ? null
                      : () => _justify(incident),
                  child: Text(l10n.faultJustifySubmit),
                ),
              ],
            ),
          ],
        ],
        if (!_allShown && incidents.length > _recent)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => setState(() => _allShown = true),
              child: Text(l10n.faultShowAll(incidents.length - _recent)),
            ),
          ),
      ],
    );
  }
}
