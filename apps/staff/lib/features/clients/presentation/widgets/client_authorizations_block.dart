import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/client_editor.dart';
import '../../domain/model/client_authorization.dart';
import '../../domain/model/clients_failure.dart';
import 'clients_failure_text.dart';

/// Lo que ha respondido a cada cosa que el centro le pide autorizar. Lo que puede cambiar
/// de palabra, fuera de una cita, se apunta aquí: si llama para decir que no quiere más
/// ofertas, o que ya no quiere fotos de sus sesiones, tiene que poder decirlo sin esperar a
/// su próxima cita.
///
/// La privacidad la acepta ella en la tablet, leyéndola: aquí no se apunta. Las fotos de sus
/// sesiones, la primera vez también: la tablet solo pregunta lo que nunca se ha respondido,
/// así que apuntarlo antes aquí le quitaría esa lectura. Una vez respondidas, se cambian de
/// palabra en los dos sentidos, que es lo que le promete la tablet. Novedades y publicidad
/// se apuntan siempre: a quien no le queda nada que hacer en la tablet no se le preguntan.
class ClientAuthorizationsBlock extends ConsumerStatefulWidget {
  const ClientAuthorizationsBlock({
    required this.clientId,
    required this.authorizations,
    required this.canChange,
    super.key,
  });

  final String clientId;
  final List<ClientAuthorization> authorizations;
  final bool canChange;

  @override
  ConsumerState<ClientAuthorizationsBlock> createState() =>
      _ClientAuthorizationsBlockState();
}

class _ClientAuthorizationsBlockState
    extends ConsumerState<ClientAuthorizationsBlock> {
  /// Quien responde con una clienta menor de edad: su nombre y su documento.
  final _guardianName = TextEditingController();
  final _guardianDocument = TextEditingController();

  /// La que se está cambiando.
  AuthorizationKind? _changing;
  bool _busy = false;
  ClientsFailure? _failure;

  @override
  void dispose() {
    _guardianName.dispose();
    _guardianDocument.dispose();
    super.dispose();
  }

  /// Quien responde con ella, tal como está escrito; `null` si falta algo.
  AuthorizationGuardian? get _guardian {
    final name = _guardianName.text.trim();
    final document = _guardianDocument.text.trim();
    return name.isEmpty || document.isEmpty
        ? null
        : (name: name, document: document);
  }

  Future<void> _answer(
    ClientAuthorization authorization, {
    required bool accepted,
  }) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(clientEditorProvider)
          .answerAuthorization(
            widget.clientId,
            authorization.kind,
            accepted: accepted,
            guardian: authorization.guardianRequired ? _guardian : null,
          );
      _changing = null;
      _guardianName.clear();
      _guardianDocument.clear();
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
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final authorization in widget.authorizations) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(switch (authorization.kind) {
                        AuthorizationKind.privacy => l10n.authPrivacy,
                        AuthorizationKind.photos => l10n.authPhotos,
                        AuthorizationKind.marketing => l10n.authMarketing,
                        AuthorizationKind.publicity => l10n.authPublicity,
                      }, style: text.bodyLarge),
                    ),
                    const SizedBox(width: 12),
                    StatusTag(
                      _said(l10n, locale, authorization),
                      tone: _tone(authorization),
                    ),
                    if (widget.canChange &&
                        _spoken(authorization) &&
                        _changing != authorization.kind) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _changing = authorization.kind;
                                _failure = null;
                              }),
                        child: Text(l10n.authChange),
                      ),
                    ],
                  ],
                ),
                // Lo que se le pregunta en la tablet dice dónde, para que no parezca un fallo.
                if (_inTablet(l10n, authorization) case final where?)
                  Text(
                    where,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
              ],
            ),
          ),
          if (_changing == authorization.kind) ...[
            Text(
              l10n.authChangeAbout,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
            if (authorization.guardianRequired) ...[
              const SizedBox(height: 10),
              Text(
                l10n.authGuardianLead,
                style: text.bodyMedium?.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _guardianName,
                      enabled: !_busy,
                      onChanged: (_) => setState(() {}),
                      maxLength: 200,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: l10n.authGuardianName,
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _guardianDocument,
                      enabled: !_busy,
                      onChanged: (_) => setState(() {}),
                      maxLength: 40,
                      decoration: InputDecoration(
                        labelText: l10n.authGuardianDocument,
                        counterText: '',
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (failure != null) ...[
              const SizedBox(height: 8),
              NoticeBanner(
                text: clientsFailureText(
                  l10n,
                  failure,
                  fallback: l10n.authChangeError,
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
                      : () => setState(() => _changing = null),
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  // Con una menor, hasta que no se sabe quién responde con ella no se apunta.
                  onPressed:
                      _busy ||
                          (authorization.guardianRequired &&
                              _guardian == null) ||
                          authorization.accepted == false
                      ? null
                      : () => _answer(authorization, accepted: false),
                  child: Text(l10n.authSetNo),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed:
                      _busy ||
                          (authorization.guardianRequired &&
                              _guardian == null) ||
                          authorization.accepted == true
                      ? null
                      : () => _answer(authorization, accepted: true),
                  child: Text(l10n.authSetYes),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  /// Se puede apuntar de palabra: la privacidad nunca, y las fotos solo cuando ya las ha
  /// respondido ella.
  static bool _spoken(ClientAuthorization authorization) =>
      authorization.published &&
      switch (authorization.kind) {
        AuthorizationKind.privacy => false,
        AuthorizationKind.photos => authorization.accepted != null,
        AuthorizationKind.marketing || AuthorizationKind.publicity => true,
      };

  /// Dónde se le pregunta, si es en la tablet y aún le falta; `null` si no hay que decirlo.
  static String? _inTablet(
    AppLocalizations l10n,
    ClientAuthorization authorization,
  ) {
    if (!authorization.published) {
      return null;
    }
    return switch (authorization.kind) {
      // Sin aceptarla, se le vuelve a pedir.
      AuthorizationKind.privacy when authorization.accepted != true =>
        l10n.authPrivacyInTablet,
      AuthorizationKind.photos when authorization.accepted == null =>
        l10n.authPhotosInTablet,
      _ => null,
    };
  }

  /// Qué significa su respuesta: el sí, en orden; el no, una respuesta más; sin responder,
  /// algo que falta; y si el centro no lo pide, no cuenta.
  static StatusTone _tone(ClientAuthorization authorization) =>
      switch (authorization.accepted) {
        true => StatusTone.positive,
        false => StatusTone.neutral,
        null when authorization.published => StatusTone.attention,
        null => StatusTone.inactive,
      };

  static String _said(
    AppLocalizations l10n,
    String locale,
    ClientAuthorization authorization,
  ) {
    final accepted = authorization.accepted;
    if (accepted == null) {
      // Sin texto publicado no hay nada que responder.
      return authorization.published ? l10n.authUnanswered : l10n.authNotAsked;
    }
    final decidedAt = authorization.decidedAt;
    final answer = accepted ? l10n.authYes : l10n.authNo;
    return decidedAt == null
        ? answer
        : '$answer · ${DateFormat.yMMMd(locale).format(decidedAt)}';
  }
}
