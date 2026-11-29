import 'package:embed_shared/templates/template_content.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/widgets/panel_card.dart';
import '../../../l10n/app_localizations.dart';
import '../application/offering_ports.dart';
import '../domain/model/base_text.dart';
import 'base_text_view.dart';
import 'widgets/template_text.dart';

/// Los textos base: la biblioteca de documentos de la que parten los centros, por lo que
/// son. Tocar uno lo abre; arriba se da de alta uno nuevo.
class BaseTextsScreen extends ConsumerStatefulWidget {
  const BaseTextsScreen({super.key});

  @override
  ConsumerState<BaseTextsScreen> createState() => _BaseTextsScreenState();
}

class _BaseTextsScreenState extends ConsumerState<BaseTextsScreen> {
  /// El país elegido; `null` para el primero.
  String? _countryCode;

  /// El texto que se está viendo, por su identificador.
  String? _openId;
  bool _creating = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final dates = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final countries = ref.watch(offerCountriesProvider);
    final country =
        countries.value
            ?.where((country) => country.code == _countryCode)
            .firstOrNull ??
        countries.value?.firstOrNull;
    final texts = country == null
        ? null
        : ref.watch(baseTextsProvider(country.code));
    final loaded = texts?.value;
    final open = loaded?.where((text) => text.id == _openId).firstOrNull;

    if (country != null && (open != null || _creating)) {
      return BaseTextView(
        key: ValueKey(open?.id ?? 'nuevo'),
        country: country,
        text: open,
        onClose: () => setState(() {
          _openId = null;
          _creating = false;
        }),
      );
    }

    String about(BaseText text) {
      final day = dates.format(text.publishedOn);
      return text.kind.questionnaire
          ? l10n.baseTextVersionQuestions(
              text.content.questions.length,
              text.version,
              day,
            )
          : l10n.baseTextVersion(text.version, day);
    }

    Widget line(BaseText text) => DecoratedBox(
      key: ValueKey(text.id),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.mist)),
      ),
      child: InkWell(
        onTap: () => setState(() => _openId = text.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  text.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: text.active ? null : AppColors.inkMuted,
                  ),
                ),
              ),
              Expanded(flex: 3, child: Text(about(text), style: muted)),
              SizedBox(
                width: 100,
                child: text.active
                    ? null
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StatusTag(
                          l10n.offeredRetired,
                          tone: StatusTone.inactive,
                        ),
                      ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ],
          ),
        ),
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.sectionBaseTexts, style: text.headlineLarge),
                    const SizedBox(height: 6),
                    Text(l10n.baseTextsAbout, style: muted),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              FilledButton(
                onPressed: country == null
                    ? null
                    : () => setState(() => _creating = true),
                child: Text(l10n.baseTextNew),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Con un solo país no hay nada que elegir.
          if ((countries.value?.length ?? 0) > 1) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in countries.value!)
                  OptionButton(
                    pill: true,
                    label: option.name,
                    selected: option.code == country?.code,
                    onTap: () => setState(() => _countryCode = option.code),
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          if (loaded == null)
            countries.hasError || (texts?.hasError ?? false)
                ? Row(
                    children: [
                      Expanded(
                        child: Text(l10n.baseTextsLoadError, style: muted),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.invalidate(offerCountriesProvider);
                          if (country != null) {
                            ref.invalidate(baseTextsProvider(country.code));
                          }
                        },
                        child: Text(l10n.retry),
                      ),
                    ],
                  )
                : const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
          else if (loaded.isEmpty)
            Text(l10n.baseTextsNone, style: muted)
          else
            // Por lo que son, y dentro primero los que se ofrecen.
            for (final kind in TemplateKind.values)
              if (loaded.any((text) => text.kind == kind)) ...[
                PanelCard(
                  title: templateKindName(l10n, kind).toUpperCase(),
                  children: [
                    for (final active in const [true, false])
                      for (final text in loaded)
                        if (text.kind == kind && text.active == active)
                          line(text),
                  ],
                ),
                const SizedBox(height: 14),
              ],
        ],
      ),
    );
  }
}
