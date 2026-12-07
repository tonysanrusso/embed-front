import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/unsaved_changes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/team_member.dart';
import 'settings_card.dart';
import 'team_exceptions_form.dart';
import 'team_levels_form.dart';
import 'team_member_form.dart';
import 'team_pin_form.dart';
import 'team_roster.dart';
import 'team_schedule_form.dart';
import 'team_services_form.dart';
import 'team_shifts_form.dart';
import 'team_text.dart';

/// El apartado «Equipo»: quién trabaja en el centro y, al tocar a alguien, su ficha.
class TeamPane extends ConsumerStatefulWidget {
  const TeamPane({
    required this.clinicalRecord,
    required this.onChanged,
    super.key,
  });

  /// El centro lleva ficha clínica: solo entonces se pregunta quién la ve.
  final bool clinicalRecord;

  /// Ha cambiado alguien del equipo: la agenda pinta a quien atiende.
  final VoidCallback onChanged;

  @override
  ConsumerState<TeamPane> createState() => _TeamPaneState();
}

class _TeamPaneState extends ConsumerState<TeamPane> {
  /// Se está viendo una ficha y no la lista.
  bool _editing = false;

  /// De quién es la ficha abierta; `null` si es de alguien nuevo.
  TeamMember? _member;

  /// Cada ficha que se abre empieza de cero.
  int _opened = 0;
  bool _showFormer = false;

  void _open(TeamMember? member) => setState(() {
    _editing = true;
    _member = member;
    _opened++;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(teamSheetProvider);
    final sheet = loaded.hasValue ? loaded.requireValue : null;
    final member = _member;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_editing || sheet == null) ...[
            Text(
              l10n.settingsTeam,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 18),
            SettingsCard(
              title: l10n.teamCard,
              value: loaded,
              onRetry: () => ref.invalidate(teamSheetProvider),
              builder: (sheet) => _TeamList(
                sheet: sheet,
                showFormer: _showFormer,
                onToggleFormer: () =>
                    setState(() => _showFormer = !_showFormer),
                onOpen: _open,
              ),
            ),
            // El cuadrante, en cuanto se sabe quién hay en el equipo.
            if (sheet != null) ...[
              const SizedBox(height: 14),
              TeamRoster(members: sheet.members, onOpen: _open),
            ],
            const SizedBox(height: 14),
            SettingsCard(
              title: l10n.teamLevelsCard,
              value: loaded,
              onRetry: () => ref.invalidate(teamSheetProvider),
              builder: (sheet) => TeamLevelsForm(sheet: sheet),
            ),
            const SizedBox(height: 14),
            SettingsCard(
              title: l10n.teamShiftsCard,
              value: ref.watch(workShiftsProvider),
              onRetry: () => ref.invalidate(workShiftsProvider),
              builder: (shifts) =>
                  TeamShiftsForm(shifts: shifts, onChanged: widget.onChanged),
            ),
          ] else ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () async {
                  if (await UnsavedChangesScope.confirmLeave(context) &&
                      mounted) {
                    setState(() => _editing = false);
                  }
                },
                icon: const Icon(Icons.chevron_left),
                label: Text(l10n.settingsTeam),
              ),
            ),
            const SizedBox(height: 8),
            SettingsFrame(
              title: member == null
                  ? l10n.teamNew
                  : member.data.fullName.toUpperCase(),
              child: TeamMemberForm(
                key: ValueKey(_opened),
                sheet: sheet,
                member: member,
                clinicalRecord: widget.clinicalRecord,
                onSaved: (saved) {
                  setState(() => _member = saved);
                  widget.onChanged();
                },
              ),
            ),
            // El horario es de quien atiende; quien empieza a atender ya tiene el del centro.
            if (member != null &&
                member.data.active &&
                member.data.attends) ...[
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.teamScheduleCard,
                value: ref.watch(staffScheduleProvider(member.id)),
                onRetry: () => ref.invalidate(staffScheduleProvider(member.id)),
                builder: (schedule) => TeamScheduleForm(
                  key: ValueKey('schedule-${member.id}'),
                  employeeId: member.id,
                  schedule: schedule,
                  onChanged: widget.onChanged,
                ),
              ),
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.teamServicesCard,
                value: ref.watch(memberServicesProvider(member.id)),
                onRetry: () =>
                    ref.invalidate(memberServicesProvider(member.id)),
                builder: (services) => TeamServicesForm(
                  key: ValueKey('services-${member.id}'),
                  employeeId: member.id,
                  services: services,
                ),
              ),
              const SizedBox(height: 14),
              SettingsCard(
                title: l10n.teamExceptionsCard,
                value: ref.watch(staffExceptionsProvider(member.id)),
                onRetry: () =>
                    ref.invalidate(staffExceptionsProvider(member.id)),
                builder: (exceptions) => TeamExceptionsForm(
                  key: ValueKey('exceptions-${member.id}'),
                  employeeId: member.id,
                  exceptions: exceptions,
                  onChanged: widget.onChanged,
                ),
              ),
            ],
            // El PIN es de quien ya existe y sigue aquí.
            if (member != null && member.data.active) ...[
              const SizedBox(height: 14),
              SettingsFrame(
                title: l10n.teamPinCard,
                child: TeamPinForm(
                  key: ValueKey('pin-${member.id}'),
                  member: member,
                  onSaved: () => setState(
                    () => _member = TeamMember(
                      id: member.id,
                      data: member.data,
                      pinSet: true,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _TeamList extends StatelessWidget {
  const _TeamList({
    required this.sheet,
    required this.showFormer,
    required this.onToggleFormer,
    required this.onOpen,
  });

  final TeamSheet sheet;
  final bool showFormer;
  final VoidCallback onToggleFormer;
  final void Function(TeamMember? member) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final former = sheet.former;
    final shown = [...sheet.working, if (showFormer) ...former];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, member) in shown.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.line),
          _MemberRow(
            member: member,
            does: teamDoes(l10n, sheet, member.data),
            onTap: () => onOpen(member),
          ),
        ],
        const SizedBox(height: 12),
        // En una pantalla estrecha el segundo pasa a la línea de abajo.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            OutlinedButton(
              onPressed: () => onOpen(null),
              child: Text(l10n.teamAdd),
            ),
            if (former.isNotEmpty)
              TextButton(
                onPressed: onToggleFormer,
                child: Text(
                  showFormer
                      ? l10n.teamHideFormer
                      : l10n.teamShowFormer(former.length),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.does,
    required this.onTap,
  });

  final TeamMember member;
  final String does;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final data = member.data;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: teamColor(data.color) ?? AppColors.mist,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.fullName,
                    style: text.titleMedium?.copyWith(
                      color: data.active ? null : AppColors.inkMuted,
                    ),
                  ),
                  if (data.active)
                    Text(
                      does,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (!data.active)
              StatusTag(l10n.teamFormer, tone: StatusTone.inactive)
            // Sin PIN no puede entrar: que se vea desde la lista.
            else if (!member.pinSet)
              StatusTag(l10n.teamNoPin, tone: StatusTone.attention),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}
