import 'package:embed_shared/ui/widgets/inline_error.dart';
import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/team_editor.dart';
import '../../domain/model/settings_failure.dart';
import '../../domain/model/team_member.dart';
import 'save_row.dart';
import 'settings_failure_text.dart';
import 'team_handover.dart';
import 'team_text.dart';

/// La ficha de alguien del equipo, para darle de alta o para cambiarla. Cada bloque sale
/// solo si hace falta: lo de profesional, si atiende; lo clínico, si el centro lo lleva.
class TeamMemberForm extends ConsumerStatefulWidget {
  const TeamMemberForm({
    required this.sheet,
    required this.member,
    required this.clinicalRecord,
    required this.onSaved,
    super.key,
  });

  final TeamSheet sheet;

  /// De quién es la ficha; `null` si es de alguien nuevo.
  final TeamMember? member;
  final bool clinicalRecord;

  /// Se ha guardado: así ha quedado.
  final void Function(TeamMember saved) onSaved;

  @override
  ConsumerState<TeamMemberForm> createState() => _TeamMemberFormState();
}

class _TeamMemberFormState extends ConsumerState<TeamMemberForm> {
  /// Quién es ya en el servidor; `null` hasta que se da de alta.
  late TeamMember? _member = widget.member;
  late final _name = TextEditingController(text: _saved?.fullName ?? '');
  late final _email = TextEditingController(text: _saved?.email ?? '');
  late final _phone = TextEditingController(text: _saved?.phone ?? '');
  late final _document = TextEditingController(
    text: _saved?.documentNumber ?? '',
  );
  late final _license = TextEditingController(
    text: _saved?.licenseNumber ?? '',
  );
  late bool _attends = _saved?.attends ?? false;
  late TeamRole? _desk = _saved?.desk;
  late String? _documentType = _saved?.documentType;
  late String? _levelId = _saved?.levelId;
  late String? _color = _saved?.color;
  late bool _clinical = _saved?.clinicalPermission ?? false;
  late bool _scheduling = _saved?.schedulingPermission ?? false;
  late bool _charging = _saved?.chargingPermission ?? false;

  /// Se ha tocado algo: hasta entonces no se señala lo que falta.
  bool _touched = false;
  bool _askLeave = false;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  TeamMemberData? get _saved => _member?.data;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _document.dispose();
    _license.dispose();
    super.dispose();
  }

  static String? _orNull(String text) =>
      text.trim().isEmpty ? null : text.trim();

  /// Lo escrito, tal como se guardaría.
  TeamMemberData get _typed {
    final number = _orNull(_document.text);
    // Reservar y cobrar aparte son de quien solo atiende. Si pasa a llevar algo del
    // centro ya los tiene por ello, y no se le guardan: así no vuelven solos el día que
    // deje de llevarlo.
    final onlyAttends = _attends && _desk == null;
    return TeamMemberData(
      fullName: _name.text.trim(),
      roles: {if (_attends) TeamRole.professional, ?_desk},
      email: _orNull(_email.text)?.toLowerCase(),
      phone: _orNull(_phone.text),
      // Un tipo sin número no es un documento.
      documentType: number == null ? null : _documentType,
      documentNumber: number,
      licenseNumber: _orNull(_license.text),
      levelId: _levelId,
      color: _color,
      clinicalPermission: _clinical,
      schedulingPermission: onlyAttends && _scheduling,
      chargingPermission: onlyAttends && _charging,
      active: _saved?.active ?? true,
    );
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _touched = true;
    _askLeave = false;
    _failure = null;
    _justSaved = false;
  });

  void _setAttends(bool attends) => _touch(() {
    _attends = attends;
    // Quien atiende ve la ficha clínica, salvo que se le quite.
    if (attends) {
      _clinical = true;
    }
  });

  Future<void> _save(TeamMemberData data) async {
    setState(() {
      _busy = true;
      _failure = null;
      _askLeave = false;
    });
    try {
      final editor = ref.read(teamEditorProvider);
      final member = _member;
      final saved = member == null
          ? await editor.add(data)
          : await editor.save(member.id, data);
      _member = saved;
      _justSaved = true;
      widget.onSaved(saved);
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
    final sheet = widget.sheet;
    final member = _member;
    final saved = _saved;
    final typed = _typed;
    final failure = _failure;
    final former = saved != null && !saved.active;
    final hint = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldNudge(
          child: TextField(
            controller: _name,
            onChanged: (_) => _touch(() {}),
            maxLength: 150,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.teamName,
              counterText: '',
              errorText: _touched && typed.fullName.isEmpty
                  ? l10n.teamNameRequired
                  : null,
            ),
          ),
        ),
        const Divider(height: 28, color: AppColors.line),
        // Dos preguntas: si atiende, y qué lleva del centro. Lo segundo es una sola
        // cosa, porque administrar ya incluye la recepción y la caja.
        Text(l10n.teamRoles, style: text.titleMedium),
        _SwitchRow(
          title: l10n.teamRoleProfessional,
          hint: l10n.teamAttendsHint,
          value: _attends,
          onChanged: _setAttends,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.teamDesk,
          style: text.bodyLarge?.copyWith(color: AppColors.ink),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final desk in const [null, TeamRole.reception, TeamRole.admin])
              OptionButton(
                label: desk == null
                    ? l10n.teamDeskNone
                    : teamRoleLabel(l10n, desk),
                selected: _desk == desk,
                pill: true,
                onTap: () => _touch(() => _desk = desk),
              ),
          ],
        ),
        if (_desk case final desk?) ...[
          const SizedBox(height: 8),
          Text(
            desk == TeamRole.admin
                ? l10n.teamDeskAdminHint
                : l10n.teamDeskReceptionHint,
            style: hint,
          ),
        ],
        if (_touched && typed.roles.isEmpty) ...[
          const SizedBox(height: 8),
          InlineError(l10n.teamRolesRequired, small: true),
        ],
        if (typed.attends) ...[
          const Divider(height: 28, color: AppColors.line),
          Text(l10n.teamAsProfessional, style: text.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(width: 170, child: Text(l10n.teamColor, style: hint)),
              for (final hex in teamColors)
                _ColorDot(
                  hex: hex,
                  selected: _color == hex,
                  // Se puede quedar sin color: tocar el suyo lo quita.
                  onTap: () =>
                      _touch(() => _color = _color == hex ? null : hex),
                ),
            ],
          ),
          if (sheet.levels.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 170,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(l10n.teamLevel, style: hint),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OptionButton(
                        label: l10n.teamNoLevel,
                        selected: _levelId == null,
                        pill: true,
                        onTap: () => _touch(() => _levelId = null),
                      ),
                      for (final level in sheet.levels)
                        OptionButton(
                          label: level.name,
                          selected: _levelId == level.id,
                          pill: true,
                          onTap: () => _touch(() => _levelId = level.id),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (widget.clinicalRecord) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _license,
              onChanged: (_) => _touch(() {}),
              maxLength: 50,
              decoration: InputDecoration(
                labelText: l10n.teamLicense,
                counterText: '',
              ),
            ),
          ],
        ],
        // El permiso es el mismo; lo que abre depende de si el centro lleva ficha clínica.
        const Divider(height: 28, color: AppColors.line),
        Text(l10n.teamPermissions, style: text.titleMedium),
        _SwitchRow(
          title: widget.clinicalRecord ? l10n.teamClinical : l10n.teamDocuments,
          hint: widget.clinicalRecord
              ? l10n.teamClinicalHint
              : l10n.teamDocumentsHint,
          value: _clinical,
          onChanged: (value) => _touch(() => _clinical = value),
        ),
        // Lo que quien solo atiende puede hacer además, si el centro se lo da.
        if (typed.onlyAttends) ...[
          _SwitchRow(
            title: l10n.teamScheduling,
            hint: l10n.teamSchedulingHint,
            value: _scheduling,
            onChanged: (value) => _touch(() => _scheduling = value),
          ),
          _SwitchRow(
            title: l10n.teamCharging,
            hint: l10n.teamChargingHint,
            value: _charging,
            onChanged: (value) => _touch(() => _charging = value),
          ),
        ],
        const Divider(height: 28, color: AppColors.line),
        Text(l10n.teamData, style: text.titleMedium),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _phone,
                onChanged: (_) => _touch(() {}),
                maxLength: 30,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.teamPhone,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FieldNudge(
                child: TextField(
                  controller: _email,
                  onChanged: (_) => _touch(() {}),
                  maxLength: 254,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.teamEmail,
                    counterText: '',
                    // A quien administra, con él entra y ahí le llega la invitación.
                    helperText: typed.administers
                        ? l10n.teamEmailAdminHint
                        : null,
                    errorText: typed.emailMissing
                        ? l10n.teamEmailRequired
                        : typed.emailValid
                        ? null
                        : l10n.teamEmailInvalid,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final kind in sheet.documentKinds)
              Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: OptionButton(
                  label: kind.name,
                  selected: _documentType == kind.code,
                  pill: true,
                  onTap: () => _touch(
                    () => _documentType = _documentType == kind.code
                        ? null
                        : kind.code,
                  ),
                ),
              ),
            Expanded(
              child: FieldNudge(
                child: TextField(
                  controller: _document,
                  onChanged: (_) => _touch(() {}),
                  maxLength: 30,
                  keyboardType:
                      sheet.documentKinds.any(
                        (kind) => kind.code == _documentType && kind.digitsOnly,
                      )
                      ? TextInputType.number
                      : TextInputType.text,
                  decoration: InputDecoration(
                    labelText: l10n.teamDocumentNumber,
                    counterText: '',
                    errorText: typed.documentTypeMissing
                        ? l10n.teamDocumentTypeMissing
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 18),
        // Quien atiende y se va, o deja de atender, no puede dejar citas por delante:
        // aquí se ven y se pasan de una vez a otra persona.
        if (member != null &&
            saved != null &&
            saved.attends &&
            (_askLeave ||
                failure?.reason == SettingsFailureReason.hasAppointments))
          TeamHandover(
            member: member,
            others: [
              for (final other in sheet.members)
                if (other.id != member.id &&
                    other.data.active &&
                    other.data.attends)
                  other,
            ],
          ),
        if (_askLeave && saved != null) ...[
          Text(l10n.teamLeaveAsk, style: text.bodyMedium),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() => _askLeave = false),
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                // Se va como está guardada: lo que hubiera a medio escribir no cuenta.
                onPressed: _busy
                    ? null
                    : () => _save(saved.withActive(active: false)),
                child: Text(l10n.teamLeaveConfirm),
              ),
            ],
          ),
        ] else
          Row(
            children: [
              if (former)
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _save(saved.withActive(active: true)),
                  child: Text(l10n.teamRejoin),
                )
              else if (saved != null)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                  onPressed: _busy
                      ? null
                      : () => setState(() => _askLeave = true),
                  child: Text(l10n.teamLeave),
                ),
              Expanded(
                child: SaveRow(
                  saved: _justSaved,
                  changed: typed != saved && (saved != null || _touched),
                  onSave: _busy || !typed.valid || typed == saved
                      ? null
                      : () => _save(typed),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Un permiso que se da o se quita, con lo que supone.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.bodyLarge?.copyWith(color: AppColors.ink),
                ),
                Text(
                  hint,
                  style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Un color de los de la agenda; el elegido lleva un aro.
class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.hex,
    required this.selected,
    required this.onTap,
  });

  final String hex;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: hex,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white,
              border: Border.all(
                color: selected ? AppColors.ink : AppColors.white,
                width: 2,
              ),
            ),
            padding: const EdgeInsets.all(3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: teamColor(hex),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
