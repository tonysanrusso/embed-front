import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/client_words.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../l10n/app_localizations.dart';
import '../application/client_form_error.dart';
import '../application/client_picker_controller.dart';
import '../application/client_picker_state.dart';
import '../domain/model/client_summary.dart';
import 'booking_messages.dart';
import '../../../core/ui/widgets/flow_top_bar.dart';
import '../../../core/ui/widgets/tag_chips.dart';

/// Primer paso de la reserva: para quién es la cita. Se busca a la clienta y se entra con
/// un toque, o se la da de alta con nombre y teléfono.
class ClientStep extends ConsumerStatefulWidget {
  const ClientStep({
    required this.about,
    required this.canRegister,
    required this.onPicked,
    required this.onClose,
    this.onAnonymous,
    super.key,
  });

  /// Sigue sin ficha, para alguien de paso. Solo lo hay al atender sin cita, y entonces
  /// este paso pregunta a quién se atiende.
  final VoidCallback? onAnonymous;

  /// El día para el que se abre la cita, tal y como se muestra arriba.
  final String about;

  /// Quien reserva puede dar de alta clientas: administradoras y recepción. Una
  /// profesional con permiso de agenda solo da cita a quien ya tiene ficha.
  final bool canRegister;
  final ValueChanged<ClientSummary> onPicked;
  final VoidCallback onClose;

  @override
  ConsumerState<ClientStep> createState() => _ClientStepState();
}

class _ClientStepState extends ConsumerState<ClientStep> {
  static final _startsWithLetter = RegExp(r'^\p{L}', unicode: true);

  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// Las veces que se ha pedido el alta: si algo sigue mal, el campo vuelve a avisar.
  int _attempts = 0;

  Future<void> _register({bool confirmedNew = false}) async {
    // Cada intento se hace notar, aunque lo que falte sea lo mismo que antes.
    setState(() => _attempts++);
    final client = await ref
        .read(clientPickerControllerProvider.notifier)
        .register(
          fullName: _name.text,
          phone: _phone.text,
          confirmedNew: confirmedNew,
        );
    if (client != null && mounted) {
      widget.onPicked(client);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(clientPickerControllerProvider);
    final controller = ref.read(clientPickerControllerProvider.notifier);
    final failure = state.failure;

    // Si se busca un nombre que no existe, es que es nueva: el nombre ya queda puesto en
    // el alta para no escribirlo dos veces.
    ref.listen(clientPickerControllerProvider, (previous, next) {
      final searched = (previous?.searching ?? false) && !next.searching;
      if (searched &&
          next.results.isEmpty &&
          next.failure == null &&
          widget.canRegister &&
          _name.text.isEmpty &&
          _startsWithLetter.hasMatch(next.query)) {
        _name.text = next.query;
      }
    });

    return Column(
      children: [
        FlowTopBar(
          icon: Icons.close,
          tooltip: l10n.bookingClose,
          onPressed: widget.onClose,
          title: widget.onAnonymous == null
              ? l10n.bookingTitle
              : l10n.walkInTitle,
          about: widget.about,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.onAnonymous == null
                            ? l10n.bookingStepClient
                            : l10n.walkInStepClient,
                        style: text.labelSmall,
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        autofocus: true,
                        onChanged: controller.search,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(
                          fontSize: 18,
                          color: AppColors.ink,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.bookingSearchLabel,
                          prefixIcon: const Icon(Icons.search),
                        ),
                      ),
                      SizedBox(
                        height: 16,
                        child: state.searching
                            ? const Center(
                                child: LinearProgressIndicator(minHeight: 2),
                              )
                            : null,
                      ),
                      if (failure != null) ...[
                        NoticeBanner(text: bookingFailureText(l10n, failure)),
                        const SizedBox(height: 12),
                      ],
                      Expanded(child: _results(l10n, text, state)),
                      if (widget.onAnonymous case final onAnonymous?) ...[
                        const SizedBox(height: 12),
                        Material(
                          color: AppColors.white,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.walkInAnonymousTitle,
                                        style: text.titleMedium,
                                      ),
                                      Text(
                                        l10n.walkInAnonymousHint,
                                        style: text.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton(
                                  onPressed: onAnonymous,
                                  child: Text(l10n.walkInAnonymousGo),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.canRegister) ...[
                  const SizedBox(width: 40),
                  SizedBox(
                    width: 400,
                    child: _NewClientPanel(
                      name: _name,
                      phone: _phone,
                      state: state,
                      attempt: _attempts,
                      onChanged: controller.formChanged,
                      onRegister: _register,
                      onPicked: widget.onPicked,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _results(
    AppLocalizations l10n,
    TextTheme text,
    ClientPickerState state,
  ) {
    if (!state.hasQuery) {
      return Text(l10n.bookingSearchHint, style: text.bodyLarge);
    }
    if (state.results.isEmpty) {
      return state.searching || state.failure != null
          ? const SizedBox.shrink()
          : Text(
              widget.canRegister
                  ? l10n.bookingSearchEmpty(
                      ClientWords.of(context).none,
                      state.query,
                    )
                  : l10n.bookingSearchEmptyAskFrontDesk(
                      ClientWords.of(context).none,
                      state.query,
                    ),
              style: text.bodyLarge,
            );
    }
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: state.results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final client = state.results[index];
        return _ClientTile(
          key: ValueKey(client.id),
          client: client,
          onTap: () => widget.onPicked(client),
        );
      },
    );
  }
}

class _ClientTile extends StatelessWidget {
  const _ClientTile({required this.client, required this.onTap, super.key});

  final ClientSummary client;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final document = client.documentNumber;
    return Material(
      color: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: AppColors.mist),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(client.fullName, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        document == null
                            ? client.phone
                            : '${client.phone} · $document',
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (client.tags.isNotEmpty) ...[
                  const SizedBox(width: 16),
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TagChips(tags: client.tags),
                    ),
                  ),
                ],
                const SizedBox(width: 16),
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                  child: Text(
                    client.fullRegistration
                        ? l10n.bookingRegistrationFull
                        : l10n.bookingRegistrationBasic,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Alta rápida de una clienta nueva, con el aviso de teléfono repetido.
class _NewClientPanel extends StatelessWidget {
  const _NewClientPanel({
    required this.name,
    required this.phone,
    required this.state,
    required this.attempt,
    required this.onChanged,
    required this.onRegister,
    required this.onPicked,
  });

  final TextEditingController name;
  final TextEditingController phone;
  final ClientPickerState state;

  /// Las veces que se ha pedido el alta.
  final int attempt;
  final VoidCallback onChanged;
  final Future<void> Function({bool confirmedNew}) onRegister;
  final ValueChanged<ClientSummary> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      // Ajustado para que, con el teclado en pantalla, quepa entera: el nombre, el
      // teléfono y su botón, sin tener que deslizarla.
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 20),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bookingFirstTimeTitle,
              style: text.headlineMedium?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(l10n.bookingFirstTimeBody, style: text.bodyMedium),
            const SizedBox(height: 12),
            FieldNudge(
              attempt: attempt,
              child: TextField(
                controller: name,
                onChanged: (_) => onChanged(),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.bookingNameLabel,
                  errorText: state.formError == ClientFormError.nameRequired
                      ? l10n.bookingNameRequired
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FieldNudge(
              attempt: attempt,
              child: TextField(
                controller: phone,
                onChanged: (_) => onChanged(),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onRegister(),
                decoration: InputDecoration(
                  labelText: l10n.bookingPhoneLabel,
                  hintText: l10n.bookingPhoneHint,
                  errorText: state.formError == ClientFormError.phoneInvalid
                      ? l10n.bookingPhoneInvalid
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (state.duplicates.isEmpty)
              FilledButton(
                onPressed: state.registering ? null : onRegister,
                child: Text(l10n.bookingRegister),
              )
            else
              _DuplicateNotice(
                duplicates: state.duplicates,
                busy: state.registering,
                onPicked: onPicked,
                onOtherPerson: () => onRegister(confirmedNew: true),
              ),
          ],
        ),
      ),
    );
  }
}

/// Ya hay alguien con ese teléfono: se usa su ficha o se confirma que es otra persona.
class _DuplicateNotice extends StatelessWidget {
  const _DuplicateNotice({
    required this.duplicates,
    required this.busy,
    required this.onPicked,
    required this.onOtherPerson,
  });

  final List<ClientSummary> duplicates;
  final bool busy;
  final ValueChanged<ClientSummary> onPicked;
  final VoidCallback onOtherPerson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.warningSoft,
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bookingDuplicate(ClientWords.of(context).a),
              style: text.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.warning,
              ),
            ),
            for (final client in duplicates) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(client.fullName, style: text.titleMedium),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: busy ? null : () => onPicked(client),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: Text(l10n.bookingUseExisting),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: busy ? null : onOtherPerson,
                child: Text(l10n.bookingOtherPerson),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
