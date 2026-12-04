import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/camera/capture_host.dart';
import '../../../core/ui/widgets/fit_or_scroll.dart';
import '../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../l10n/app_localizations.dart';
import '../application/agenda_controller.dart';
import '../application/visit_flow_providers.dart';
import '../domain/model/agenda_failure.dart';
import '../domain/model/appointment_service.dart';
import '../domain/model/photo_moment.dart';
import '../domain/model/session_note.dart';
import '../domain/model/session_note_field.dart';
import 'widgets/session_photos.dart';

/// Cerrar la sesión de un servicio: las notas que su profesional deja escritas (los campos
/// que el centro ha definido para ese servicio y unas observaciones) y, a un lado, las
/// fotos de después. Las notas se pueden dejar para más tarde: el servicio se finaliza igual
/// y siguen pendientes.
///
/// Sirve también para completar lo que quedó pendiente, con el servicio ya finalizado.
class FinishServiceFlow extends ConsumerWidget {
  const FinishServiceFlow({
    required this.appointmentId,
    required this.service,
    required this.about,
    required this.finishing,
    required this.onClose,
    required this.onDone,
    super.key,
  });

  final String appointmentId;
  final AppointmentService service;

  /// De quién es la cita, para la barra superior.
  final String about;

  /// El servicio está en curso y se va a finalizar. Si no, ya lo está y solo se completa
  /// lo que quedó pendiente.
  final bool finishing;
  final VoidCallback onClose;

  /// Guardado y, si tocaba, finalizado: lo que hay que decirle a quien lo ha hecho.
  final ValueChanged<String> onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final key = (appointmentId: appointmentId, lineId: service.lineId);
    // Qué lleva la sesión de este servicio lo dicen los pasos de la cita. Lo que ya se
    // tenía se conserva mientras se vuelve a pedir: hacer una foto los pone al día, y eso no
    // puede llevarse lo que se está escribiendo.
    final flow = ref.watch(visitFlowProvider(appointmentId));
    final steps = flow.value;
    final photos = steps?.photosStep(service.lineId, PhotoMoment.after);
    final note = steps != null && steps.takesNotes(service.lineId)
        ? ref.watch(sessionNoteProvider(key))
        : null;
    final value = note?.value;

    return CaptureHost(
      builder: (context, takePhoto) => Material(
        color: AppColors.stone,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FlowTopBar(
              icon: Icons.arrow_back,
              tooltip: l10n.finishBack,
              onPressed: onClose,
              title: finishing
                  ? l10n.serviceFinish(service.serviceName)
                  : l10n.notesTitle(service.serviceName),
              about: about,
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: steps == null
                        ? Center(
                            child: flow.hasError
                                ? Text(
                                    l10n.flowLoadError,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge,
                                  )
                                : const CircularProgressIndicator(),
                          )
                        : note == null
                        ? _PlainFinish(
                            appointmentId: appointmentId,
                            service: service,
                            finishing: finishing,
                            onClose: onClose,
                            onDone: () => onDone(l10n.finishDonePlain),
                          )
                        : value != null
                        ? _NoteForm(
                            appointmentId: appointmentId,
                            service: service,
                            note: value,
                            finishing: finishing,
                            onDone: ({required completed}) => onDone(
                              finishing
                                  ? (completed
                                        ? l10n.finishDone
                                        : l10n.finishDoneLater)
                                  : (completed
                                        ? l10n.notesDone
                                        : l10n.notesSaved),
                            ),
                          )
                        : note.hasError
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.notesLoadError,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton(
                                  onPressed: () =>
                                      ref.invalidate(sessionNoteProvider(key)),
                                  child: Text(l10n.retry),
                                ),
                              ],
                            ),
                          )
                        : const Center(child: CircularProgressIndicator()),
                  ),
                  if (photos != null)
                    Container(
                      width: 400,
                      padding: const EdgeInsets.fromLTRB(28, 32, 28, 20),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        border: Border(left: BorderSide(color: AppColors.mist)),
                      ),
                      child: SessionPhotos(
                        appointmentId: appointmentId,
                        lineId: service.lineId,
                        moment: PhotoMoment.after,
                        step: photos,
                        awaitsAnswer: steps!.photosAwaitAnswer,
                        takePhoto: takePhoto,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un servicio que no lleva notas: aquí solo se hacen sus fotos y, si sigue en curso, se
/// finaliza.
class _PlainFinish extends ConsumerStatefulWidget {
  const _PlainFinish({
    required this.appointmentId,
    required this.service,
    required this.finishing,
    required this.onClose,
    required this.onDone,
  });

  final String appointmentId;
  final AppointmentService service;
  final bool finishing;
  final VoidCallback onClose;
  final VoidCallback onDone;

  @override
  ConsumerState<_PlainFinish> createState() => _PlainFinishState();
}

class _PlainFinishState extends ConsumerState<_PlainFinish> {
  bool _busy = false;
  AgendaFailure? _failure;

  Future<void> _finish() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    // Al finalizar el último servicio la cita se cierra y esta pantalla puede desmontarse
    // antes de que la acción vuelva: el aviso no depende de que siga montada.
    final onDone = widget.onDone;
    final failure = await ref
        .read(agendaControllerProvider.notifier)
        .finishService(widget.appointmentId, widget.service.lineId);
    if (failure == null) {
      onDone();
      return;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _failure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final failure = _failure;
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.finishPlain, style: text.bodyLarge),
          const Spacer(),
          if (failure != null) ...[
            NoticeBanner(text: _failureText(l10n, failure)),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _busy
                ? null
                : widget.finishing
                ? _finish
                : widget.onClose,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 64),
              padding: const EdgeInsets.symmetric(horizontal: 40),
            ),
            child: Text(
              widget.finishing ? l10n.finishConfirm : l10n.photosDone,
            ),
          ),
        ],
      ),
    );
  }
}

/// Por qué no se ha podido guardar o finalizar, ya escrito.
String _failureText(AppLocalizations l10n, AgendaFailure failure) =>
    switch (failure.reason) {
      AgendaFailureReason.unreachable => l10n.errorUnreachable,
      AgendaFailureReason.outdated => l10n.detailOutdated,
      AgendaFailureReason.centerSuspended => l10n.errorCenterSuspended,
      AgendaFailureReason.alertsPending ||
      AgendaFailureReason.wrongPin ||
      AgendaFailureReason.pinLocked ||
      AgendaFailureReason.photosNotAuthorized ||
      AgendaFailureReason.unexpected => l10n.errorUnexpected,
    };

class _NoteForm extends ConsumerStatefulWidget {
  const _NoteForm({
    required this.appointmentId,
    required this.service,
    required this.note,
    required this.finishing,
    required this.onDone,
  });

  final String appointmentId;
  final AppointmentService service;
  final SessionNote note;
  final bool finishing;
  final void Function({required bool completed}) onDone;

  @override
  ConsumerState<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends ConsumerState<_NoteForm> {
  // El alto para el que está compuesto el formulario; por debajo (el teclado) se desliza.
  static const _formHeight = 560.0;

  /// Lo escrito en cada campo, por su nombre. Empieza con lo ya guardado.
  late final Map<String, String> _values = Map.of(widget.note.values);
  late final _observations = TextEditingController(
    text: widget.note.observations,
  );

  bool _busy = false;
  AgendaFailure? _failure;

  @override
  void dispose() {
    _observations.dispose();
    super.dispose();
  }

  void _set(String label, String value) => setState(() {
    value.trim().isEmpty ? _values.remove(label) : _values[label] = value;
  });

  Future<void> _save({required bool complete}) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    // Al finalizar el último servicio la cita se cierra y esta pantalla puede desmontarse
    // antes de que la acción vuelva: el aviso no depende de que siga montada.
    final onDone = widget.onDone;
    final failure = await ref
        .read(agendaControllerProvider.notifier)
        .writeSessionNote(
          widget.appointmentId,
          widget.service.lineId,
          note: widget.note,
          values: _values,
          observations: _observations.text,
          complete: complete,
          finish: widget.finishing,
        );
    if (failure == null) {
      onDone(completed: complete);
      return;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _failure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final note = widget.note;
    final failure = _failure;
    final observations = _observations.text;
    final valid = note.valid(_values);
    final completable = note.completableWith(_values, observations);
    final written = note.anythingIn(_values, observations);

    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
      child: FitOrScroll(
        minHeight: _formHeight,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.notesLabel, style: text.labelSmall),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _fields(l10n, text, note),
                        TextField(
                          controller: _observations,
                          enabled: !_busy,
                          minLines: 4,
                          maxLines: 8,
                          maxLength: 5000,
                          textCapitalization: TextCapitalization.sentences,
                          // Los botones se encienden con lo que se va escribiendo.
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: l10n.notesObservations,
                            alignLabelWithHint: true,
                            counterText: '',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (failure != null) ...[
                  NoticeBanner(text: _failureText(l10n, failure)),
                  const SizedBox(height: 12),
                ] else if (!completable) ...[
                  // Un botón apagado sin explicación desconcierta: se dice qué falta.
                  Text(
                    written ? l10n.notesMissing : l10n.notesEmpty,
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    FilledButton(
                      onPressed: _busy || !completable
                          ? null
                          : () => _save(complete: true),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 64),
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                      ),
                      child: Text(
                        widget.finishing
                            ? l10n.finishConfirm
                            : l10n.notesComplete,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: OutlinedButton(
                        // Finalizar sin notas siempre se puede; guardarlas a medias, solo
                        // si hay algo y lo escrito vale.
                        onPressed:
                            _busy || !valid || (!widget.finishing && !written)
                            ? null
                            : () => _save(complete: false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 64),
                        ),
                        child: Text(
                          widget.finishing
                              ? l10n.finishLater
                              : l10n.notesSaveDraft,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Los campos de la plantilla del servicio: las listas, como opciones que se tocan; el
  /// resto, de dos en dos.
  Widget _fields(AppLocalizations l10n, TextTheme text, SessionNote note) {
    String label(SessionNoteField field) =>
        field.mandatory ? '${field.label} *' : field.label;
    final selects = note.fields.where(
      (field) => field.kind == NoteFieldKind.select,
    );
    final typed = note.fields
        .where((field) => field.kind != NoteFieldKind.select)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in selects) ...[
          Text(
            label(field),
            style: text.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in field.options)
                OptionButton(
                  label: option,
                  selected: _values[field.label] == option,
                  pill: true,
                  // Tocar la elegida la quita: un campo opcional puede quedar vacío.
                  onTap: _busy
                      ? null
                      : () => _set(
                          field.label,
                          _values[field.label] == option ? '' : option,
                        ),
                ),
            ],
          ),
          const SizedBox(height: 18),
        ],
        if (typed.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 16.0;
              final width = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: 16,
                children: [
                  for (final field in typed)
                    SizedBox(
                      width: width,
                      // Lo mal escrito se dice también con un toque de atención.
                      child: Nudge(
                        pulse: _mistyped(field) ? field.label : null,
                        child: TextFormField(
                          key: ValueKey(field.label),
                          initialValue: _values[field.label],
                          enabled: !_busy,
                          maxLength: 500,
                          keyboardType: field.kind == NoteFieldKind.number
                              ? const TextInputType.numberWithOptions(
                                  decimal: true,
                                )
                              : TextInputType.text,
                          onChanged: (value) => _set(field.label, value),
                          decoration: InputDecoration(
                            labelText: label(field),
                            counterText: '',
                            errorText: _mistyped(field)
                                ? l10n.notesNumberInvalid
                                : null,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        if (note.fields.isNotEmpty) const SizedBox(height: 18),
      ],
    );
  }

  /// Hay algo escrito en el campo que no vale para él: letras donde va un número.
  bool _mistyped(SessionNoteField field) {
    final value = _values[field.label]?.trim() ?? '';
    return value.isNotEmpty && !field.accepts(value);
  }
}
