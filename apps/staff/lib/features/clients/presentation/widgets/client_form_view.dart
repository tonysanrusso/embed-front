import 'package:embed_shared/ui/widgets/nudge.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/phone/phone_prefix.dart';
import '../../../../core/ui/client_words.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/client_editor.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/client_draft.dart';
import '../../domain/model/client_list_item.dart';
import '../../domain/model/client_profile.dart';
import '../../domain/model/client_tag.dart';
import '../../domain/model/clients_failure.dart';
import 'clients_failure_text.dart';
import 'day_text.dart';

/// Los datos de una clienta, para darla de alta o para rectificarlos.
///
/// Con el nombre y el teléfono basta; el documento y la fecha de nacimiento se piden
/// cuando un servicio los necesita. Al dar de alta, si ya hay alguien con ese teléfono se
/// avisa al lado, sin impedir guardar: dos clientas pueden compartirlo.
class ClientFormView extends ConsumerStatefulWidget {
  const ClientFormView({
    required this.editing,
    required this.canCreateTags,
    required this.onClose,
    required this.onSaved,
    required this.onOpenExisting,
    super.key,
  });

  /// La ficha que se rectifica; `null` si es un alta.
  final ClientProfile? editing;

  /// Quien rellena puede crear una etiqueta nueva: es cosa de quien lleva la recepción.
  /// Quien completa los datos de alguien a quien atiende elige entre las que hay.
  final bool canCreateTags;
  final VoidCallback onClose;

  /// Se ha guardado: la clienta con ese identificador.
  final ValueChanged<String> onSaved;

  /// Ya estaba registrada: se abre su ficha en vez de crear otra.
  final ValueChanged<String> onOpenExisting;

  @override
  ConsumerState<ClientFormView> createState() => _ClientFormViewState();
}

class _ClientFormViewState extends ConsumerState<ClientFormView> {
  // Lo que se espera tras la última tecla antes de buscar a quien ya tenga ese teléfono.
  static const _typingPause = Duration(milliseconds: 400);

  late final _name = TextEditingController(text: widget.editing?.fullName);
  late final _phone = TextEditingController(text: widget.editing?.phone);
  late final _email = TextEditingController(text: widget.editing?.email);
  late final _number = TextEditingController(
    text: widget.editing?.documentNumber,
  );
  late final _birth = TextEditingController(
    text: switch (widget.editing?.birthDate) {
      null => null,
      final birthDate => dayText(birthDate),
    },
  );
  late final _notes = TextEditingController(
    text: widget.editing?.internalNotes,
  );

  // El foco de cada dato que puede impedir guardar, para llevar hasta él.
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _numberFocus = FocusNode();
  final _birthFocus = FocusNode();
  final _emailFocus = FocusNode();

  /// El tipo de documento elegido, por su código; `null` hasta que se elige o se cargan.
  late String? _type = widget.editing?.documentType;

  /// Las etiquetas con las que queda.
  late final _tagIds = {
    for (final tag in widget.editing?.tags ?? const <ClientTag>[]) tag.id,
  };

  /// La etiqueta nueva que se está escribiendo, para crearla y ponérsela.
  final _newTag = TextEditingController();

  /// Se ha pedido crear una etiqueta: el campo para escribirla está a la vista.
  bool _addingTag = false;
  bool _creatingTag = false;
  ClientsFailure? _tagFailure;

  /// El teléfono, ya completo, por el que se pregunta si alguien lo tiene.
  String? _phoneToCheck;
  Timer? _pause;

  /// Ya se ha intentado guardar: desde entonces se dice lo que falta.
  bool _tried = false;

  /// Las veces que se ha intentado guardar: lo que siga mal vuelve a avisar.
  int _attempts = 0;
  bool _saving = false;
  ClientsFailure? _failure;

  @override
  void dispose() {
    _pause?.cancel();
    for (final field in [
      _name,
      _phone,
      _email,
      _number,
      _birth,
      _notes,
      _newTag,
    ]) {
      field.dispose();
    }
    for (final focus in [
      _nameFocus,
      _phoneFocus,
      _numberFocus,
      _birthFocus,
      _emailFocus,
    ]) {
      focus.dispose();
    }
    super.dispose();
  }

  /// Lleva a la vista, con el cursor dentro, el dato que impide guardar: con el teclado en
  /// pantalla el formulario está deslizado y su aviso puede haber quedado fuera.
  void _show(FocusNode field) {
    if (!field.hasFocus) {
      // Al recibir el cursor, el campo se trae él mismo a la vista.
      field.requestFocus();
      return;
    }
    final context = field.context;
    if (context != null) {
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 200),
        ),
      );
    }
  }

  /// El teléfono escrito, con el prefijo del país del centro si no lo traía.
  String get _typedPhone =>
      withCountryPrefix(_phone.text, ref.read(phonePrefixProvider));

  ClientDraft _draft(String? defaultType) => ClientDraft(
    fullName: _name.text,
    phone: _typedPhone,
    email: _email.text,
    documentType: _type ?? defaultType,
    documentNumber: _number.text,
    birthDate: parseDay(_birth.text),
    internalNotes: _notes.text,
    tagIds: {..._tagIds},
  );

  bool get _birthInvalid =>
      _birth.text.trim().isNotEmpty && parseDay(_birth.text) == null;

  void _phoneTyped(String _) {
    setState(() {});
    if (widget.editing != null) {
      return;
    }
    _pause?.cancel();
    _pause = Timer(_typingPause, () {
      final draft = ClientDraft(fullName: '', phone: _typedPhone);
      setState(() => _phoneToCheck = draft.phoneInvalid ? null : draft.phone);
    });
  }

  /// Crea la etiqueta escrita y se la pone: no hay que salir de sus datos para tenerla.
  Future<void> _createTag() async {
    setState(() {
      _creatingTag = true;
      _tagFailure = null;
    });
    try {
      final tag = await ref
          .read(clientEditorProvider)
          .createTag(name: _newTag.text.trim());
      _tagIds.add(tag.id);
      _newTag.clear();
      _addingTag = false;
    } on ClientsFailure catch (failure) {
      _tagFailure = failure;
    }
    if (mounted) {
      setState(() => _creatingTag = false);
    }
  }

  Future<void> _save(String? defaultType) async {
    final draft = _draft(defaultType);
    setState(() {
      _tried = true;
      _attempts++;
      _failure = null;
    });
    // El primero que esté mal, en el orden en que se leen.
    final wrong = draft.nameMissing
        ? _nameFocus
        : draft.phoneInvalid
        ? _phoneFocus
        : _birthInvalid
        ? _birthFocus
        : draft.emailInvalid
        ? _emailFocus
        : null;
    if (wrong != null) {
      _show(wrong);
      return;
    }
    setState(() => _saving = true);
    final editor = ref.read(clientEditorProvider);
    final editing = widget.editing;
    try {
      final String id;
      if (editing == null) {
        id = await editor.register(draft);
      } else {
        await editor.update(editing.id, draft);
        id = editing.id;
      }
      if (mounted) {
        widget.onSaved(id);
      }
    } on ClientsFailure catch (failure) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failure = failure;
        });
        if (failure.reason == ClientsFailureReason.documentInvalid) {
          _show(_numberFocus);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final editing = widget.editing;
    final types = ref.watch(clientDocumentTypesProvider).value ?? const [];
    final defaultType = types.firstOrNull?.code;
    final selected = _type ?? defaultType;
    final draft = _draft(defaultType);
    final failure = _failure;
    final phoneToCheck = _phoneToCheck;
    // Las que el centro tiene en uso y, además, las que ella ya tenía aunque se hayan
    // retirado: las conserva hasta que se le quiten.
    final offered = [
      for (final tag
          in ref.watch(clientTagsProvider).value ?? const <ClientTag>[])
        if (tag.active) tag,
    ];
    final tagFailure = _tagFailure;
    final tags = [
      ...offered,
      for (final tag in editing?.tags ?? const <ClientTag>[])
        if (offered.every((other) => other.id != tag.id)) tag,
    ];
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.close,
            tooltip: l10n.clientFormClose,
            onPressed: widget.onClose,
            title: editing == null
                ? ClientWords.of(context).newOne
                : l10n.clientFormEditTitle,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  // Con el teclado en pantalla el formulario se desliza: lo que se
                  // escribe queda a la vista. Entero, y no una lista que monta solo lo
                  // visible: al guardar hay que poder llevar al dato que esté mal.
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l10n.clientFormEssential, style: text.labelSmall),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: FieldNudge(
                                attempt: _attempts,
                                child: TextField(
                                  controller: _name,
                                  focusNode: _nameFocus,
                                  onChanged: (_) => setState(() {}),
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.clientFormName,
                                    errorText: _tried && draft.nameMissing
                                        ? l10n.clientFormNameMissing
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: FieldNudge(
                                attempt: _attempts,
                                child: TextField(
                                  controller: _phone,
                                  focusNode: _phoneFocus,
                                  onChanged: _phoneTyped,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9+\s().-]'),
                                    ),
                                  ],
                                  decoration: InputDecoration(
                                    labelText: l10n.clientFormPhone,
                                    hintText: l10n.clientFormPhoneHint,
                                    errorText: _tried && draft.phoneInvalid
                                        ? l10n.clientFormPhoneInvalid
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Text(
                          l10n.clientFormForServices,
                          style: text.labelSmall,
                        ),
                        const SizedBox(height: 12),
                        if (types.isNotEmpty) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final type in types)
                                OptionButton(
                                  label: type.name,
                                  selected: type.code == selected,
                                  pill: true,
                                  onTap: () =>
                                      setState(() => _type = type.code),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: FieldNudge(
                                attempt: _attempts,
                                child: TextField(
                                  controller: _number,
                                  focusNode: _numberFocus,
                                  keyboardType:
                                      types.any(
                                        (type) =>
                                            type.code == selected &&
                                            type.digitsOnly,
                                      )
                                      ? TextInputType.number
                                      : TextInputType.text,
                                  onChanged: (_) =>
                                      setState(() => _failure = null),
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.clientFormNumber,
                                    errorText:
                                        failure?.reason ==
                                            ClientsFailureReason.documentInvalid
                                        ? l10n.clientFormDocumentInvalid
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: FieldNudge(
                                attempt: _attempts,
                                child: TextField(
                                  controller: _birth,
                                  focusNode: _birthFocus,
                                  onChanged: (_) => setState(() {}),
                                  keyboardType: TextInputType.datetime,
                                  inputFormatters: const [DayInputFormatter()],
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.clientFormBirth,
                                    hintText: l10n.clientFormBirthHint,
                                    errorText: switch (dayProblem(
                                      _birth.text,
                                    )) {
                                      final problem?
                                          when _tried && _birthInvalid =>
                                        dayProblemText(l10n, problem),
                                      _ => null,
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Text(l10n.clientFormOptional, style: text.labelSmall),
                        const SizedBox(height: 12),
                        FieldNudge(
                          attempt: _attempts,
                          child: TextField(
                            controller: _email,
                            focusNode: _emailFocus,
                            onChanged: (_) => setState(() {}),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: l10n.clientFormEmail,
                              errorText: _tried && draft.emailInvalid
                                  ? l10n.clientFormEmailInvalid
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _notes,
                          minLines: 2,
                          maxLines: 4,
                          maxLength: 4000,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: l10n.clientFormNotes,
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 26),
                        Text(l10n.clientFormTags, style: text.labelSmall),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final tag in tags)
                              OptionButton(
                                label: tag.name,
                                selected: _tagIds.contains(tag.id),
                                pill: true,
                                onTap: () => setState(() {
                                  if (!_tagIds.remove(tag.id)) {
                                    _tagIds.add(tag.id);
                                  }
                                }),
                              ),
                            // La que falta se crea aquí, sin salir de sus datos.
                            if (widget.canCreateTags && !_addingTag)
                              TextButton.icon(
                                onPressed: () =>
                                    setState(() => _addingTag = true),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(0, 52),
                                ),
                                icon: const Icon(Icons.add, size: 20),
                                label: Text(l10n.clientFormAddTag),
                              ),
                          ],
                        ),
                        if (_addingTag) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              SizedBox(
                                width: 320,
                                child: TextField(
                                  controller: _newTag,
                                  autofocus: true,
                                  onChanged: (_) => setState(() {}),
                                  maxLength: 40,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: InputDecoration(
                                    labelText: l10n.clientFormNewTag,
                                    counterText: '',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              OutlinedButton(
                                onPressed:
                                    _creatingTag || _newTag.text.trim().isEmpty
                                    ? null
                                    : _createTag,
                                child: Text(l10n.clientFormCreateTag),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: _creatingTag
                                    ? null
                                    : () => setState(() {
                                        _addingTag = false;
                                        _tagFailure = null;
                                        _newTag.clear();
                                      }),
                                child: Text(l10n.cancel),
                              ),
                            ],
                          ),
                        ],
                        if (tagFailure != null) ...[
                          const SizedBox(height: 12),
                          NoticeBanner(
                            text: clientsFailureText(
                              l10n,
                              tagFailure,
                              fallback: l10n.tagsSaveError,
                            ),
                          ),
                        ],
                        if (failure != null &&
                            failure.reason !=
                                ClientsFailureReason.documentInvalid) ...[
                          const SizedBox(height: 16),
                          NoticeBanner(
                            text: clientsFailureText(
                              l10n,
                              failure,
                              fallback: l10n.clientFormSaveError,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            FilledButton(
                              onPressed: _saving
                                  ? null
                                  : () => _save(defaultType),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 64),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                ),
                              ),
                              child: Text(
                                _saving
                                    ? l10n.clientFormSaving
                                    : editing == null
                                    ? l10n.clientFormSave(
                                        ClientWords.of(context).singular,
                                      )
                                    : l10n.clientFormSaveChanges,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                l10n.clientFormEnough,
                                style: text.bodyMedium?.copyWith(
                                  color: AppColors.inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (editing == null && phoneToCheck != null)
                  _Duplicates(
                    phone: phoneToCheck,
                    onOpen: widget.onOpenExisting,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Quién tiene ya ese teléfono: un aviso al lado del formulario, solo si hay alguien.
class _Duplicates extends ConsumerWidget {
  const _Duplicates({required this.phone, required this.onOpen});

  final String phone;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final found = ref.watch(clientDuplicatesProvider(phone)).value ?? const [];
    if (found.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: 380,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(left: BorderSide(color: AppColors.mist)),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
        children: [
          Text(
            l10n.clientFormDuplicatesTitle,
            style: text.labelSmall?.copyWith(color: AppColors.warning),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.clientFormDuplicatesBody,
            style: text.bodyMedium?.copyWith(
              color: AppColors.inkSoft,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          for (final client in found)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Duplicate(
                client: client,
                onOpen: () => onOpen(client.id),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            l10n.clientFormDuplicatesNote,
            style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _Duplicate extends StatelessWidget {
  const _Duplicate({required this.client, required this.onOpen});

  final ClientListItem client;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: const BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(client.fullName, style: text.titleMedium),
          const SizedBox(height: 2),
          Text(
            client.phone,
            style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onOpen,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(l10n.clientFormDuplicateOpen),
          ),
        ],
      ),
    );
  }
}
