import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/client_step.dart';
import 'client_buttons.dart';
import 'client_greeting.dart';
import 'client_reader.dart';
import 'document_card.dart';
import 'document_excerpt.dart';

/// Lo que el centro le pide sobre sus datos, en una pantalla: aceptar la política de
/// privacidad, autorizar o no las fotos y, si el centro lo ofrece, lo opcional (novedades,
/// su imagen en publicidad). Son decisiones separadas y ninguna viene marcada: cada una se
/// puede rechazar sin rechazar las demás.
class PermissionsStepView extends StatefulWidget {
  const PermissionsStepView({
    required this.step,
    required this.greeting,
    required this.privacySaved,
    required this.photosSaved,
    required this.optionalSaved,
    required this.busy,
    required this.onAnswer,
    super.key,
  });

  final PermissionsStep step;

  /// Cómo se la saluda si es lo primero que ve; `null` si ya se la ha saludado.
  final String? greeting;

  /// Lo que ya está guardado cuando algo de después no se pudo guardar: eso ya no se
  /// cambia.
  final bool privacySaved;
  final bool photosSaved;
  final Set<OptionalPermission> optionalSaved;

  /// Se están guardando sus respuestas.
  final bool busy;

  /// Ha respondido. [privacy] y [photos] son `null` si eso no se le preguntaba.
  final void Function({
    bool? privacy,
    bool? photos,
    Map<OptionalPermission, bool> optional,
  })
  onAnswer;

  @override
  State<PermissionsStepView> createState() => _PermissionsStepViewState();
}

/// Lo que ha abierto para leerlo entero.
enum _Reading { privacy, photos, marketing, publicity }

class _PermissionsStepViewState extends State<PermissionsStepView> {
  /// Si acepta la política de privacidad; `null` mientras no responde.
  bool? _privacy;

  /// Si autoriza las fotos; `null` mientras no responde.
  bool? _photos;

  /// Lo que ha respondido a lo opcional.
  final _optional = <OptionalPermission, bool>{};
  _Reading? _reading;

  static _Reading _readingOf(OptionalPermission permission) =>
      switch (permission) {
        OptionalPermission.marketing => _Reading.marketing,
        OptionalPermission.publicity => _Reading.publicity,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final step = widget.step;
    final photosText = step.photosText ?? l10n.clientPhotosBody;
    String question(OptionalPermission permission) => switch (permission) {
      OptionalPermission.marketing => l10n.clientMarketingTitle,
      OptionalPermission.publicity => l10n.clientPublicityTitle,
    };
    final reading = _reading;
    if (reading != null) {
      return ClientReader(
        title: switch (reading) {
          _Reading.privacy => l10n.stepPrivacyPolicy,
          _Reading.photos => l10n.clientPhotosTitle,
          _Reading.marketing => question(OptionalPermission.marketing),
          _Reading.publicity => question(OptionalPermission.publicity),
        },
        onClose: () => setState(() => _reading = null),
        child: DocumentText(switch (reading) {
          _Reading.privacy => step.privacyText ?? '',
          _Reading.photos => photosText,
          _Reading.marketing =>
            step.optional[OptionalPermission.marketing] ?? '',
          _Reading.publicity =>
            step.optional[OptionalPermission.publicity] ?? '',
        }),
      );
    }
    // Sin aceptar la privacidad no se sigue, y entonces lo demás ya no cuenta.
    final rejected = _privacy == false;
    final ready =
        (!step.asksPrivacy || _privacy != null) &&
        (rejected ||
            ((!step.asksPhotos || _photos != null) &&
                step.optional.keys.every(_optional.containsKey)));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 380,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClientGreeting(
                greeting: widget.greeting,
                lead: l10n.clientPermissionsLead(
                  step.decisions > 1
                      ? 'several'
                      : step.asksPrivacy
                      ? 'privacy'
                      : step.asksPhotos
                      ? 'photos'
                      : 'optional',
                ),
              ),
              const Spacer(),
              // Un botón apagado sin explicación desconcierta: se dice qué falta.
              if (!ready) ...[
                Text(
                  l10n.clientPermissionsMissing(step.decisions),
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 8),
              ],
              FilledButton(
                onPressed: widget.busy || !ready
                    ? null
                    : () => widget.onAnswer(
                        privacy: step.asksPrivacy ? _privacy : null,
                        photos: step.asksPhotos ? _photos : null,
                        optional: {..._optional},
                      ),
                style: ClientButtons.primary,
                child: Text(l10n.clientContinue, style: ClientButtons.label),
              ),
            ],
          ),
        ),
        const SizedBox(width: 48),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(36, 30, 36, 30),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.all(Radius.circular(24)),
            ),
            // Con textos largos del centro, o con la letra grande, se desliza.
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (step.privacyText case final privacyText?) ...[
                    Text(
                      l10n.stepPrivacyPolicy,
                      style: text.headlineMedium?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DocumentExcerpt(
                      text: privacyText,
                      maxLines: 3,
                      onRead: () => setState(() => _reading = _Reading.privacy),
                    ),
                    const SizedBox(height: 12),
                    _Decision(
                      question: l10n.clientPrivacyRead,
                      yes: l10n.clientAccept,
                      no: l10n.clientReject,
                      optionWidth: 136,
                      answer: _privacy,
                      onAnswer: widget.busy || widget.privacySaved
                          ? null
                          : (accepted) => setState(() => _privacy = accepted),
                    ),
                    if (rejected) ...[
                      const SizedBox(height: 10),
                      Text(
                        l10n.clientPrivacyRejectHint,
                        style: text.bodyMedium,
                      ),
                    ],
                  ],
                  if (step.asksPrivacy && step.asksPhotos)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 22),
                      child: Divider(height: 1, color: AppColors.mist),
                    ),
                  if (step.asksPhotos)
                    // Sin la privacidad, lo de las fotos no se guarda: se ve apagado.
                    Opacity(
                      opacity: rejected ? 0.4 : 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Decision(
                            question: l10n.clientPhotosTitle,
                            yes: l10n.clientYes,
                            no: l10n.clientNo,
                            optionWidth: 92,
                            answer: _photos,
                            onAnswer:
                                widget.busy || widget.photosSaved || rejected
                                ? null
                                : (accepted) =>
                                      setState(() => _photos = accepted),
                          ),
                          const SizedBox(height: 8),
                          DocumentExcerpt(
                            text: photosText,
                            maxLines: 3,
                            onRead: () =>
                                setState(() => _reading = _Reading.photos),
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.clientPhotosHint, style: text.bodyMedium),
                        ],
                      ),
                    ),
                  if (step.optional.isNotEmpty) ...[
                    if (step.asksPrivacy || step.asksPhotos)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 22),
                        child: Divider(height: 1, color: AppColors.mist),
                      ),
                    // Sin la privacidad, esto tampoco se guarda: se ve apagado.
                    Opacity(
                      opacity: rejected ? 0.4 : 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.clientOptionalLead, style: text.bodyMedium),
                          for (final MapEntry(key: permission, value: body)
                              in step.optional.entries) ...[
                            const SizedBox(height: 16),
                            _Decision(
                              question: question(permission),
                              yes: l10n.clientYes,
                              no: l10n.clientNo,
                              optionWidth: 92,
                              answer: _optional[permission],
                              onAnswer:
                                  widget.busy ||
                                      rejected ||
                                      widget.optionalSaved.contains(permission)
                                  ? null
                                  : (accepted) => setState(
                                      () => _optional[permission] = accepted,
                                    ),
                            ),
                            const SizedBox(height: 8),
                            DocumentExcerpt(
                              text: body,
                              maxLines: 2,
                              onRead: () => setState(
                                () => _reading = _readingOf(permission),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Una decisión de sí o no, con sus dos respuestas al lado. Ninguna viene marcada.
class _Decision extends StatelessWidget {
  const _Decision({
    required this.question,
    required this.yes,
    required this.no,
    required this.optionWidth,
    required this.answer,
    required this.onAnswer,
  });

  final String question;
  final String yes;
  final String no;
  final double optionWidth;

  /// Lo que ha respondido; `null` si aún nada.
  final bool? answer;

  /// `null` si no se puede cambiar.
  final ValueChanged<bool>? onAnswer;

  @override
  Widget build(BuildContext context) {
    final onAnswer = this.onAnswer;
    return Row(
      children: [
        Expanded(
          child: Text(
            question,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(fontSize: 19, height: 1.35, color: AppColors.ink),
          ),
        ),
        const SizedBox(width: 20),
        SizedBox(
          width: optionWidth,
          child: OptionButton(
            label: yes,
            selected: answer == true,
            onTap: onAnswer == null ? null : () => onAnswer(true),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: optionWidth,
          child: OptionButton(
            label: no,
            selected: answer == false,
            onTap: onAnswer == null ? null : () => onAnswer(false),
          ),
        ),
      ],
    );
  }
}
