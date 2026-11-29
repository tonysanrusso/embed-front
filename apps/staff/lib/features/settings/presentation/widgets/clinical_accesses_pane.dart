import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/clinical_access.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';
import 'spoken_moment.dart';

/// El apartado «Accesos a fichas clínicas»: quién ha visto qué de la ficha de quién, y
/// cuándo, del más reciente al más antiguo. Solo se consulta: el registro lo escribe el
/// servidor cada vez que alguien abre una ficha.
class ClinicalAccessesPane extends ConsumerStatefulWidget {
  const ClinicalAccessesPane({super.key});

  @override
  ConsumerState<ClinicalAccessesPane> createState() =>
      _ClinicalAccessesPaneState();
}

class _ClinicalAccessesPaneState extends ConsumerState<ClinicalAccessesPane> {
  final _accesses = <ClinicalAccess>[];
  int _pages = 0;
  bool _hasMore = true;
  bool _loading = false;
  SettingsFailure? _failure;

  @override
  void initState() {
    super.initState();
    _more();
  }

  /// Pide el tramo siguiente, más antiguo.
  Future<void> _more() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    try {
      final page = await ref
          .read(reportsGatewayProvider)
          .clinicalAccesses(page: _pages);
      _accesses.addAll(page.accesses);
      _pages++;
      _hasMore = page.hasMore;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final failure = _failure;
    final now = DateTime.now();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsAccesses, style: text.headlineMedium),
          const SizedBox(height: 18),
          SettingsFrame(
            title: l10n.accessesCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.accessesAbout, style: muted),
                const SizedBox(height: 6),
                if (_accesses.isEmpty && !_loading && failure == null) ...[
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 12),
                  Text(l10n.accessesEmpty, style: muted),
                ],
                for (final access in _accesses) ...[
                  const Divider(height: 1, color: AppColors.line),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                access.employeeName ?? l10n.accessesSomeone,
                                style: text.titleMedium,
                              ),
                              Text(
                                l10n.accessesSaw(switch (access.resource) {
                                  ClinicalResource.record =>
                                    l10n.accessesRecord,
                                  ClinicalResource.document =>
                                    l10n.accessesDocument,
                                  ClinicalResource.questionnaire =>
                                    l10n.accessesQuestionnaire,
                                  ClinicalResource.note => l10n.accessesNote,
                                  ClinicalResource.photo => l10n.accessesPhoto,
                                }, access.clientName ?? l10n.accessesGone),
                                style: muted,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          spokenMoment(l10n, locale, access.at, now),
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                ],
                if (failure != null) ...[
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          settingsFailureText(l10n, failure),
                          style: muted,
                        ),
                      ),
                      TextButton(onPressed: _more, child: Text(l10n.retry)),
                    ],
                  ),
                ] else if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_hasMore) ...[
                  const Divider(height: 1, color: AppColors.line),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: _more,
                      child: Text(l10n.accessesMore),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
