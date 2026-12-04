import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/phone_text.dart';
import '../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../l10n/app_localizations.dart';
import '../application/client_editor.dart';
import '../application/clients_ports.dart';
import '../domain/model/client_list_item.dart';
import '../domain/model/client_profile.dart';
import '../domain/model/clients_failure.dart';
import 'widgets/clients_failure_text.dart';

/// Fusiona la ficha abierta con su duplicada: se busca la otra, se ven las dos lado a lado
/// y se decide cuál se conserva, porque los datos buenos pueden ser los de cualquiera.
class ClientMergeView extends ConsumerStatefulWidget {
  const ClientMergeView({
    required this.profile,
    required this.onClose,
    required this.onMerged,
    super.key,
  });

  /// La ficha desde la que se ha pedido fusionar.
  final ClientProfile profile;
  final VoidCallback onClose;

  /// Las fichas ya son una: la que se ha conservado.
  final ValueChanged<String> onMerged;

  @override
  ConsumerState<ClientMergeView> createState() => _ClientMergeViewState();
}

class _ClientMergeViewState extends ConsumerState<ClientMergeView> {
  // Lo que se espera tras la última tecla antes de buscar.
  static const _typingPause = Duration(milliseconds: 300);

  final _field = TextEditingController();
  Timer? _pause;

  /// Lo que se ha buscado, y lo que ha salido; `null` mientras llega.
  String _text = '';
  List<ClientListItem>? _found;
  bool _searchFailed = false;

  /// La otra ficha, ya elegida.
  ClientListItem? _other;

  /// Se conserva la otra, y no la que estaba abierta.
  bool _keepOther = false;
  bool _busy = false;
  ClientsFailure? _failure;

  @override
  void dispose() {
    _pause?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _typed(String typed) {
    _pause?.cancel();
    final text = typed.trim();
    setState(() {
      _text = text;
      _found = null;
      _searchFailed = false;
    });
    if (text.isEmpty) {
      return;
    }
    _pause = Timer(_typingPause, () async {
      try {
        final page = await ref
            .read(clientsGatewayProvider)
            .search(text, page: 0);
        if (mounted && _text == text) {
          setState(() => _found = _others(page.items));
        }
      } on ClientsFailure {
        if (mounted && _text == text) {
          setState(() => _searchFailed = true);
        }
      }
    });
  }

  /// Una ficha no se fusiona consigo misma.
  List<ClientListItem> _others(List<ClientListItem> clients) => [
    for (final client in clients)
      if (client.id != widget.profile.id) client,
  ];

  Future<void> _merge(ClientProfile other) async {
    final open = widget.profile;
    final keepId = _keepOther ? other.id : open.id;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(clientEditorProvider)
          .merge(keepId: keepId, duplicateId: _keepOther ? open.id : other.id);
      widget.onMerged(keepId);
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
    final other = _other;
    return ColoredBox(
      color: AppColors.stone,
      child: Column(
        children: [
          FlowTopBar(
            icon: Icons.close,
            tooltip: l10n.clientMergeClose,
            onPressed: widget.onClose,
            title: l10n.clientMergeScreenTitle,
            about: widget.profile.fullName,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(40, 24, 40, 28),
              children: other == null
                  ? _search(context, l10n)
                  : _compare(context, l10n, other),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _search(BuildContext context, AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyLarge?.copyWith(color: AppColors.inkMuted);
    final found = _found;
    // Sin escribir nada se proponen las que comparten su teléfono: son las candidatas.
    final samePhone = _text.isEmpty
        ? ref
              .watch(clientDuplicatesProvider(widget.profile.phone))
              .whenData(_others)
        : null;

    Widget candidate(ClientListItem client) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.white,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() {
            _other = client;
            _keepOther = false;
            _failure = null;
          }),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Text(
              [
                client.fullName,
                phoneText(client.phone),
                ?client.document,
              ].join(' · '),
              style: text.titleMedium,
            ),
          ),
        ),
      ),
    );

    return [
      TextField(
        controller: _field,
        onChanged: _typed,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          hintText: l10n.clientMergeSearchHint,
          prefixIcon: const Icon(Icons.search),
        ),
      ),
      const SizedBox(height: 20),
      if (samePhone != null) ...[
        if (samePhone.value?.isNotEmpty ?? false) ...[
          Text(l10n.clientMergeSamePhone, style: text.labelSmall),
          const SizedBox(height: 10),
          for (final client in samePhone.requireValue) candidate(client),
        ] else
          Text(l10n.clientMergeTypeHint, style: muted),
      ] else if (_searchFailed)
        Text(l10n.clientMergeSearchError, style: muted)
      else if (found == null)
        const Center(child: CircularProgressIndicator())
      else if (found.isEmpty)
        Text(l10n.clientMergeNoResults, style: muted)
      else
        for (final client in found) candidate(client),
    ];
  }

  List<Widget> _compare(
    BuildContext context,
    AppLocalizations l10n,
    ClientListItem chosen,
  ) {
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final loaded = ref.watch(clientProfileProvider(chosen.id));
    final other = loaded.value;
    final failure = _failure;

    Widget chooseAnother() => TextButton(
      onPressed: _busy ? null : () => setState(() => _other = null),
      child: Text(l10n.clientMergeChooseAnother),
    );

    if (other == null) {
      return [
        if (loaded.hasError) ...[
          NoticeBanner(
            text: clientsFailureText(
              l10n,
              loaded.error,
              fallback: l10n.clientBlockError,
            ),
          ),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: chooseAnother()),
        ] else
          const Center(child: CircularProgressIndicator()),
      ];
    }

    final kept = _keepOther ? other : widget.profile;
    final absorbed = _keepOther ? widget.profile : other;

    Widget card(ClientProfile profile, {required bool keeps}) => Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(
            color: keeps ? AppColors.accent : AppColors.line,
            width: keeps ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              keeps ? l10n.clientMergeKept : l10n.clientMergeAbsorbed,
              style: text.labelSmall?.copyWith(
                color: keeps ? AppColors.accent : null,
              ),
            ),
            const SizedBox(height: 6),
            Text(profile.fullName, style: text.titleMedium),
            const SizedBox(height: 2),
            Text(
              [
                phoneText(profile.phone),
                profile.document ?? l10n.clientMergeNoDocument,
              ].join(' · '),
              style: text.bodyMedium,
            ),
            Text(
              l10n.clientMergeSince(
                DateFormat.yMMMd(locale).format(profile.since),
              ),
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );

    return [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            card(kept, keeps: true),
            const SizedBox(width: 14),
            card(absorbed, keeps: false),
          ],
        ),
      ),
      const SizedBox(height: 14),
      NoticeBanner(
        text: [
          l10n.clientMergeWarning,
          // El teléfono de la que se absorbe solo se pierde si es otro.
          if (absorbed.phone != kept.phone)
            l10n.clientMergePhoneLost(phoneText(absorbed.phone)),
        ].join(' '),
        blocking: false,
      ),
      if (failure != null) ...[
        const SizedBox(height: 12),
        NoticeBanner(
          text: clientsFailureText(
            l10n,
            failure,
            fallback: l10n.clientMergeError,
          ),
        ),
      ],
      const SizedBox(height: 16),
      Row(
        children: [
          chooseAnother(),
          const Spacer(),
          OutlinedButton(
            onPressed: _busy
                ? null
                : () => setState(() => _keepOther = !_keepOther),
            child: Text(l10n.clientMergeSwap),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: _busy ? null : () => _merge(other),
            child: Text(l10n.clientMergeConfirm),
          ),
        ],
      ),
    ];
  }
}
