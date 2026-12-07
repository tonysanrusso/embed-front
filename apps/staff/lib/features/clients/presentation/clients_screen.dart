import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/client_words.dart';
import '../../../core/ui/clock_text.dart';
import '../../../core/ui/phone_text.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../core/ui/widgets/initials_avatar.dart';
import '../../../core/ui/widgets/tag_chips.dart';
import '../../../l10n/app_localizations.dart';
import '../application/client_search_controller.dart';
import '../application/client_search_state.dart';
import '../domain/model/client_list_item.dart';
import '../domain/model/client_profile.dart';
import '../domain/model/clients_viewer.dart';
import 'client_merge_view.dart';
import 'client_tags_view.dart';
import 'widgets/client_form_view.dart';
import 'widgets/client_record_view.dart';
import 'widgets/clients_failure_text.dart';

/// Las clientas del centro: se busca por nombre, teléfono o documento y, al tocar una, se
/// abre su ficha encima. Sin escribir nada salen todas, por nombre.
class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({
    required this.viewer,
    required this.onSeeExports,
    required this.onBook,
    super.key,
  });

  /// Quien tiene la sesión: de ello depende lo que lee de cada ficha.
  final ClientsViewer viewer;

  /// Abre la lista de copias del centro, donde se guarda el archivo de una clienta.
  final VoidCallback onSeeExports;

  /// Le reserva una cita a esa clienta; `null` si quien tiene la sesión no puede.
  final ValueChanged<ClientProfile>? onBook;

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  // Lo que se espera tras la última tecla antes de buscar: no se pregunta al servidor por
  // cada letra.
  static const _typingPause = Duration(milliseconds: 300);

  final _field = TextEditingController();
  Timer? _pause;

  /// La clienta cuya ficha está abierta; `null` si no hay ninguna.
  String? _openId;

  /// El formulario de datos está abierto: para un alta, o para rectificar esa ficha.
  ({ClientProfile? editing})? _form;

  /// La ficha que se está fusionando con su duplicada.
  ClientProfile? _merging;

  /// Las etiquetas del centro están abiertas.
  bool _tagsOpen = false;

  @override
  void dispose() {
    _pause?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _pause?.cancel();
    _pause = Timer(
      _typingPause,
      () => ref.read(clientSearchControllerProvider.notifier).search(text),
    );
  }

  void _say(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  /// Cierra el formulario y deja a la vista la ficha de esa clienta.
  void _showRecord(String clientId) => setState(() {
    _form = null;
    _openId = clientId;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(clientSearchControllerProvider);
    final openId = _openId;
    final form = _form;
    final merging = _merging;
    return ColoredBox(
      color: AppColors.stone,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 36, 40, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ClientWords.of(context).pluralTitle,
                        style: text.headlineMedium?.copyWith(fontSize: 32),
                      ),
                    ),
                    // Las etiquetas y dar de alta son cosa de recepción y de las
                    // administradoras.
                    if (widget.viewer.frontDesk) ...[
                      OutlinedButton(
                        onPressed: () => setState(() => _tagsOpen = true),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 56),
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                        ),
                        child: Text(l10n.tagsTitle),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: () =>
                            setState(() => _form = (editing: null)),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 56),
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                        ),
                        icon: const Icon(Icons.add, size: 20),
                        label: Text(ClientWords.of(context).newOne),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _field,
                  onChanged: _typed,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: l10n.clientsSearchHint,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(child: _results(l10n, text, state)),
              ],
            ),
          ),
          if (_tagsOpen)
            Positioned.fill(
              child: ClientTagsView(
                onClose: () => setState(() => _tagsOpen = false),
              ),
            ),
          if (openId != null)
            Positioned.fill(
              child: ClientRecordView(
                key: ValueKey(openId),
                clientId: openId,
                viewer: widget.viewer,
                onBack: () => setState(() => _openId = null),
                onEdit: widget.viewer.frontDesk
                    ? (profile) => setState(() => _form = (editing: profile))
                    : null,
                onBook: widget.onBook,
                onSeeExports: widget.onSeeExports,
                onMerge: (profile) => setState(() => _merging = profile),
                onSuppressed: () {
                  setState(() => _openId = null);
                  _say(l10n.clientSuppressed);
                },
              ),
            ),
          if (merging != null)
            Positioned.fill(
              child: ClientMergeView(
                key: ValueKey(merging.id),
                profile: merging,
                onClose: () => setState(() => _merging = null),
                // Queda a la vista la que se ha conservado, sea la que estaba o la otra.
                onMerged: (keptId) {
                  setState(() {
                    _merging = null;
                    _openId = keptId;
                  });
                  _say(l10n.clientMerged);
                },
              ),
            ),
          if (form != null)
            Positioned.fill(
              child: ClientFormView(
                editing: form.editing,
                // Aquí solo da de alta y rectifica quien lleva la recepción.
                canCreateTags: widget.viewer.frontDesk,
                onClose: () => setState(() => _form = null),
                // Guardada o ya existente, lo siguiente es su ficha.
                onSaved: _showRecord,
                onOpenExisting: _showRecord,
              ),
            ),
        ],
      ),
    );
  }

  Widget _results(
    AppLocalizations l10n,
    TextTheme text,
    ClientSearchState state,
  ) {
    final failure = state.failure;
    final total = state.total;
    final controller = ref.read(clientSearchControllerProvider.notifier);
    if (state.items.isEmpty) {
      if (failure != null) {
        return _Notice(
          message: clientsFailureText(
            l10n,
            failure,
            fallback: l10n.clientsLoadError(ClientWords.of(context).thePlural),
          ),
          action: l10n.retry,
          onAction: controller.retry,
        );
      }
      if (total == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Align(
        alignment: Alignment.topLeft,
        child: Text(
          state.text.isEmpty
              ? l10n.clientsNone(ClientWords.of(context).plural)
              : l10n.clientsNotFound(
                  ClientWords.sentence(ClientWords.of(context).none),
                ),
          style: text.bodyLarge,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        Text(
          l10n.clientsCount(
            total ?? 0,
            ClientWords.of(context).singular.toUpperCase(),
            ClientWords.of(context).plural.toUpperCase(),
          ),
          style: text.labelSmall,
        ),
        const SizedBox(height: 10),
        for (final client in state.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ClientRow(
              client: client,
              onOpen: () => setState(() => _openId = client.id),
            ),
          ),
        if (failure != null)
          _Notice(
            message: clientsFailureText(
              l10n,
              failure,
              fallback: l10n.clientsLoadError(
                ClientWords.of(context).thePlural,
              ),
            ),
            action: l10n.retry,
            onAction: controller.retry,
          )
        else if (state.hasMore)
          Align(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton(
                onPressed: state.loading ? null : controller.loadMore,
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                child: Text(l10n.clientsLoadMore),
              ),
            ),
          ),
      ],
    );
  }
}

/// Una clienta encontrada: tocarla abre su ficha.
class _ClientRow extends StatelessWidget {
  const _ClientRow({required this.client, required this.onOpen});

  final ClientListItem client;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final document = client.document;
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
          child: Row(
            children: [
              InitialsAvatar(name: client.fullName, size: 44),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.fullName,
                      style: text.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      document == null
                          ? phoneText(client.phone)
                          : '${phoneText(client.phone)} · $document',
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (client.tags.isNotEmpty) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TagChips(tags: client.tags, onWhite: true),
                  ),
                ),
              ],
              if (!client.fullRegistration) ...[
                const SizedBox(width: 12),
                StatusTag(l10n.clientsMissingData, tone: StatusTone.attention),
              ],
              const SizedBox(width: 20),
              _VisitMark(client: client),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lo que distingue a una clienta de otra que se llama igual: su próxima cita o, si no
/// tiene, cuándo vino por última vez.
class _VisitMark extends StatelessWidget {
  const _VisitMark({required this.client});

  final ClientListItem client;

  /// Lo que ocupa, el mismo en todas las filas para que se lean en columna.
  static const _width = 172.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final next = client.nextAppointment;
    final last = client.lastVisit;
    final (label, value) = next != null
        ? (
            l10n.clientsNextAppointment,
            '${DateFormat.MMMEd(locale).format(next)} · '
                '${clockText(next.hour * 60 + next.minute)}',
          )
        : last != null
        ? (l10n.clientsLastVisit, DateFormat.yMMMd(locale).format(last))
        : (null, l10n.clientsNeverCame);
    return SizedBox(
      width: _width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (label != null) Text(label, style: text.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: text.bodyMedium?.copyWith(
              color: next != null ? AppColors.ink : AppColors.inkMuted,
              fontWeight: next != null ? FontWeight.w600 : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Algo que no se ha podido cargar, con cómo volver a intentarlo.
class _Notice extends StatelessWidget {
  const _Notice({
    required this.message,
    required this.action,
    required this.onAction,
  });

  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }
}
