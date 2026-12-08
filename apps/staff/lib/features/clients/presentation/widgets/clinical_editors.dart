import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/clinical_editor.dart';
import '../../domain/model/clients_failure.dart';
import '../../domain/model/clinical_record.dart';
import 'clients_failure_text.dart';
import 'day_text.dart';

/// Las alertas de la ficha de una clienta, con cómo anotar una y cómo retirar las que se
/// anotaron a mano. Las que salen de su cuestionario no se retiran: son sus respuestas.
class AlertsEditor extends ConsumerStatefulWidget {
  const AlertsEditor({required this.clientId, required this.alerts, super.key});

  final String clientId;
  final List<ClinicalAlert> alerts;

  @override
  ConsumerState<AlertsEditor> createState() => _AlertsEditorState();
}

class _AlertsEditorState extends ConsumerState<AlertsEditor> {
  final _description = TextEditingController();

  /// Se está anotando una alerta nueva.
  bool _adding = false;
  AlertKind _kind = AlertKind.allergy;

  /// La alerta que se ha pedido retirar y está a la espera de confirmación.
  String? _removingId;
  bool _busy = false;
  ClientsFailure? _failure;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(ClinicalEditor editor) change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await change(ref.read(clinicalEditorProvider));
      if (mounted) {
        setState(() {
          _busy = false;
          _adding = false;
          _removingId = null;
          _description.clear();
        });
      }
    } on ClientsFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.alerts.isEmpty)
          Text(
            l10n.clientNoAlerts,
            style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
          ),
        for (final alert in widget.alerts)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _removingId == alert.id
                ? Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.alertRemoveAsk,
                          style: text.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _run(
                                (editor) => editor.removeAlert(
                                  widget.clientId,
                                  alert.id,
                                ),
                              ),
                        child: Text(l10n.alertRemove),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() => _removingId = null),
                        child: Text(l10n.cancel),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.description,
                              style: text.titleMedium?.copyWith(
                                color: AppColors.warning,
                              ),
                            ),
                            Text(
                              switch (alert.kind) {
                                AlertKind.allergy => l10n.alertKindAllergy,
                                AlertKind.contraindication =>
                                  l10n.alertKindContraindication,
                                AlertKind.questionnaire =>
                                  l10n.alertKindQuestionnaire,
                              },
                              style: text.bodySmall?.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (alert.manual)
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => setState(() => _removingId = alert.id),
                          child: Text(l10n.alertRemove),
                        ),
                    ],
                  ),
          ),
        const SizedBox(height: 8),
        if (!_adding)
          OutlinedButton(
            onPressed: () => setState(() => _adding = true),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(l10n.alertAdd),
          )
        else ...[
          Wrap(
            spacing: 8,
            children: [
              for (final kind in const [
                AlertKind.allergy,
                AlertKind.contraindication,
              ])
                OptionButton(
                  label: kind == AlertKind.allergy
                      ? l10n.alertKindAllergy
                      : l10n.alertKindContraindication,
                  selected: kind == _kind,
                  pill: true,
                  onTap: () => setState(() => _kind = kind),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _description,
            onChanged: (_) => setState(() {}),
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.alertDescription,
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          _FormButtons(
            busy: _busy,
            onSave: _description.text.trim().isEmpty
                ? null
                : () => _run(
                    (editor) => editor.addAlert(
                      widget.clientId,
                      kind: _kind,
                      description: _description.text,
                    ),
                  ),
            onCancel: () => setState(() {
              _adding = false;
              _failure = null;
              _description.clear();
            }),
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 10),
          NoticeBanner(
            text: clientsFailureText(
              l10n,
              failure,
              fallback: l10n.clinicalSaveError,
            ),
          ),
        ],
      ],
    );
  }
}

/// Las pruebas de alergia que se le han hecho, con cómo anotar otra. No se borran.
class AllergyTestsEditor extends ConsumerStatefulWidget {
  const AllergyTestsEditor({
    required this.clientId,
    required this.tests,
    super.key,
  });

  final String clientId;
  final List<AllergyTest> tests;

  @override
  ConsumerState<AllergyTestsEditor> createState() => _AllergyTestsEditorState();
}

class _AllergyTestsEditorState extends ConsumerState<AllergyTestsEditor> {
  final _day = TextEditingController();
  final _substance = TextEditingController();
  final _result = TextEditingController();

  bool _adding = false;
  bool _tried = false;
  bool _busy = false;
  ClientsFailure? _failure;

  @override
  void dispose() {
    _day.dispose();
    _substance.dispose();
    _result.dispose();
    super.dispose();
  }

  void _close() => setState(() {
    _adding = false;
    _tried = false;
    _failure = null;
    _day.clear();
    _substance.clear();
    _result.clear();
  });

  Future<void> _save() async {
    final testedOn = parseDay(_day.text);
    setState(() {
      _tried = true;
      _failure = null;
    });
    if (testedOn == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      final substance = _substance.text.trim();
      await ref
          .read(clinicalEditorProvider)
          .addAllergyTest(
            widget.clientId,
            AllergyTest(
              testedOn: testedOn,
              substance: substance.isEmpty ? null : substance,
              result: _result.text.trim(),
            ),
          );
      if (mounted) {
        _busy = false;
        _close();
      }
    } on ClientsFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.tests.isEmpty)
          Text(
            l10n.clinicalNoAllergies,
            style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
          ),
        for (final test in widget.tests)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              [
                DateFormat.yMMMd(locale).format(test.testedOn),
                ?test.substance,
                test.result,
              ].join(' · '),
              style: text.bodyLarge,
            ),
          ),
        const SizedBox(height: 8),
        if (!_adding)
          OutlinedButton(
            onPressed: () => setState(() {
              _adding = true;
              _day.text = dayText(DateTime.now());
            }),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(l10n.allergyAdd),
          )
        else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 200,
                child: FieldNudge(
                  child: TextField(
                    controller: _day,
                    keyboardType: TextInputType.datetime,
                    inputFormatters: const [DayInputFormatter()],
                    decoration: InputDecoration(
                      labelText: l10n.allergyDate,
                      errorText: switch (dayProblem(_day.text)) {
                        final problem? when _tried => dayProblemText(
                          l10n,
                          problem,
                        ),
                        _ => null,
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _substance,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.allergySubstance,
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _result,
            onChanged: (_) => setState(() {}),
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.allergyResult,
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          _FormButtons(
            busy: _busy,
            onSave: _result.text.trim().isEmpty ? null : _save,
            onCancel: _close,
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 10),
          NoticeBanner(
            text: clientsFailureText(
              l10n,
              failure,
              fallback: l10n.clinicalSaveError,
            ),
          ),
        ],
      ],
    );
  }
}

/// Guardar o dejarlo, al pie de lo que se está anotando.
class _FormButtons extends StatelessWidget {
  const _FormButtons({
    required this.busy,
    required this.onSave,
    required this.onCancel,
  });

  final bool busy;

  /// `null` mientras falte algo por escribir.
  final VoidCallback? onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        FilledButton(
          onPressed: busy ? null : onSave,
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          child: Text(l10n.clinicalSave),
        ),
        const SizedBox(width: 8),
        TextButton(onPressed: busy ? null : onCancel, child: Text(l10n.cancel)),
      ],
    );
  }
}
