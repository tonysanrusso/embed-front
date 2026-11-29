import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/client_words.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/widgets/flow_top_bar.dart';
import '../../../../core/ui/widgets/tag_chips.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/client_authorization.dart';
import '../../domain/model/client_profile.dart';
import '../../domain/model/clients_failure.dart';
import '../../domain/model/clients_viewer.dart';
import '../../domain/model/clinical_record.dart';
import 'client_credit_block.dart';
import 'client_attendance_block.dart';
import 'client_authorizations_block.dart';
import 'client_maintenance_block.dart';
import 'client_visits_block.dart';
import 'client_clinical_view.dart';
import 'client_documents_view.dart';
import 'client_photos_view.dart';
import 'clients_failure_text.dart';
import 'full_view.dart';
import 'record_block.dart';

/// Lo que se ve de una clienta a la derecha de sus datos.
enum _Tab { summary, clinical, photos, documents }

/// La ficha de una clienta: a la izquierda quién es y cómo contactarla; a la derecha, lo
/// que conviene saber antes de atenderla: sus alertas, sus faltas y lo que ha autorizado.
/// Quien tiene permiso clínico tiene además su ficha clínica y sus fotos, en pestañas.
///
/// Cada bloque se pide por separado: si uno falla, los demás se siguen viendo.
class ClientRecordView extends ConsumerStatefulWidget {
  const ClientRecordView({
    required this.clientId,
    required this.viewer,
    required this.onBack,
    required this.onEdit,
    required this.onSeeExports,
    required this.onMerge,
    required this.onSuppressed,
    super.key,
  });

  final String clientId;

  /// Quien tiene la sesión: de ello depende lo que lee de la ficha.
  final ClientsViewer viewer;
  final VoidCallback onBack;

  /// Abre sus datos para rectificarlos; `null` si quien tiene la sesión no puede.
  final ValueChanged<ClientProfile>? onEdit;

  /// Abre la lista de copias, donde se guarda el archivo con sus datos.
  final VoidCallback onSeeExports;

  /// Abre la fusión de esta ficha con su duplicada.
  final ValueChanged<ClientProfile> onMerge;

  /// Sus datos se han suprimido: la ficha ya no tiene nada que enseñar.
  final VoidCallback onSuppressed;

  @override
  ConsumerState<ClientRecordView> createState() => _ClientRecordViewState();
}

class _ClientRecordViewState extends ConsumerState<ClientRecordView> {
  _Tab _tab = _Tab.summary;

  /// La foto que se está viendo a pantalla completa; `null` si ninguna.
  String? _photoId;

  /// El documento firmado que se está leyendo a pantalla completa; `null` si ninguno.
  SignedDocument? _document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final clientId = widget.clientId;
    final profile = ref.watch(clientProfileProvider(clientId));
    final loaded = profile.value;
    final photoId = _photoId;
    final document = _document;
    return Material(
      color: AppColors.stone,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FlowTopBar(
                icon: Icons.arrow_back,
                tooltip: l10n.clientBack(ClientWords.of(context).pluralTitle),
                onPressed: widget.onBack,
                title: ClientWords.of(context).pluralTitle,
              ),
              Expanded(
                child: loaded != null
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Identity(
                            profile: loaded,
                            onEdit: switch (widget.onEdit) {
                              null => null,
                              final edit => () => edit(loaded),
                            },
                          ),
                          Expanded(child: _content(l10n)),
                        ],
                      )
                    : Center(
                        child: profile.hasError
                            ? _failed(l10n, text, profile.error)
                            : const CircularProgressIndicator(),
                      ),
              ),
            ],
          ),
          if (photoId != null)
            Positioned.fill(
              child: PhotoFullView(
                photoId: photoId,
                onClose: () => setState(() => _photoId = null),
              ),
            ),
          if (document != null)
            Positioned.fill(
              child: DocumentFullView(
                document: document,
                onClose: () => setState(() => _document = null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _failed(AppLocalizations l10n, TextTheme text, Object? error) {
    final reason = error is ClientsFailure ? error.reason : null;
    // Una ficha fusionada o suprimida no vuelve: no tiene sentido reintentar.
    if (reason == ClientsFailureReason.gone) {
      return Text(l10n.clientGone, style: text.bodyLarge);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          clientsFailureText(l10n, error, fallback: l10n.clientLoadError),
          style: text.bodyLarge,
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () =>
              ref.invalidate(clientProfileProvider(widget.clientId)),
          child: Text(l10n.retry),
        ),
      ],
    );
  }

  /// La parte derecha: el resumen y, para quien puede verlas, las pestañas de lo que el
  /// centro tenga: la ficha clínica, sus fotos y lo que ha firmado.
  Widget _content(AppLocalizations l10n) {
    final viewer = widget.viewer;
    final tabs = [
      _Tab.summary,
      if (viewer.readsClinicalRecord) _Tab.clinical,
      if (viewer.readsClinicalRecord && viewer.clinicalPhotos) _Tab.photos,
      if (viewer.readsDocuments) _Tab.documents,
    ];
    if (tabs.length == 1) {
      return _summary(l10n);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tab in tabs)
                OptionButton(
                  label: switch (tab) {
                    _Tab.summary => l10n.clientTabSummary,
                    _Tab.clinical => l10n.clientTabClinical,
                    _Tab.photos => l10n.clientTabPhotos,
                    _Tab.documents => l10n.clientTabDocuments,
                  },
                  selected: tab == _tab,
                  pill: true,
                  onTap: () => setState(() => _tab = tab),
                ),
            ],
          ),
        ),
        Expanded(
          child: switch (_tab) {
            _Tab.summary => _summary(l10n),
            _Tab.clinical => ClientClinicalView(clientId: widget.clientId),
            _Tab.photos => ClientPhotosView(
              clientId: widget.clientId,
              onOpen: (photoId) => setState(() => _photoId = photoId),
            ),
            _Tab.documents => ClientDocumentsView(
              clientId: widget.clientId,
              onOpen: (document) => setState(() => _document = document),
            ),
          },
        ),
      ],
    );
  }

  Widget _summary(AppLocalizations l10n) {
    final clientId = widget.clientId;
    final attendance = ref.watch(clientAttendanceProvider(clientId));
    final authorizations = ref.watch(clientAuthorizationsProvider(clientId));
    // Quien puede leer la ficha clínica ve lo que dicen sus alertas; los demás, solo si
    // las tiene.
    // Y en un centro sin ficha clínica no hay alertas de las que hablar.
    final AsyncValue<List<String>?>? alerts = !widget.viewer.clinicalRecord
        ? null
        : widget.viewer.clinicalPermission
        ? ref
              .watch(clinicalRecordProvider(clientId))
              .whenData(
                (record) => [
                  for (final alert in record.alerts) alert.description,
                ],
              )
        : ref
              .watch(clientHasAlertsProvider(clientId))
              .whenData((has) => has ? null : const []);
    // Una columna y no una lista perezosa: son pocos bloques, y así están todos aunque
    // los de arriba ocupen la pantalla.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (alerts != null) ...[
            RecordBlock(
              title: l10n.clientAlertsTitle,
              value: alerts,
              builder: (alerts) => _Alerts(descriptions: alerts),
              // Las alertas se leen sobre su propio color cuando las hay.
              tinted: alerts.value?.isNotEmpty ?? alerts.hasValue,
            ),
            const SizedBox(height: 14),
          ],
          ClientVisitsBlock(
            clientId: clientId,
            currency: widget.viewer.currency,
          ),
          const SizedBox(height: 14),
          RecordBlock(
            title: l10n.clientAttendanceTitle,
            value: attendance,
            builder: (attendance) => ClientAttendanceBlock(
              clientId: clientId,
              attendance: attendance,
              // Justificar una falta es cosa de una administradora.
              canJustify: widget.viewer.admin,
            ),
          ),
          // El saldo lo ve quien lleva la caja.
          if (widget.viewer.frontDesk) ...[
            const SizedBox(height: 14),
            RecordBlock(
              title: l10n.clientCreditTitle,
              value: ref.watch(clientCreditProvider(clientId)),
              builder: (credit) => ClientCreditBlock(
                clientId: clientId,
                credit: credit,
                currency: widget.viewer.currency,
                canRefund: widget.viewer.admin,
              ),
            ),
          ],
          const SizedBox(height: 14),
          RecordBlock(
            title: l10n.clientAuthTitle,
            value: authorizations,
            builder: (authorizations) => ClientAuthorizationsBlock(
              clientId: clientId,
              // Un centro que no hace fotos clínicas no tiene nada que decir de ellas.
              authorizations: [
                for (final authorization in authorizations)
                  if (authorization.kind != AuthorizationKind.photos ||
                      widget.viewer.clinicalPhotos)
                    authorization,
              ],
              canChange: widget.viewer.frontDesk,
            ),
          ),
          // Exportar, fusionar y suprimir es cosa de una administradora.
          if (widget.viewer.admin) ...[
            const SizedBox(height: 14),
            RecordBlock(
              title: l10n.clientMaintenanceTitle,
              value: ref.watch(clientProfileProvider(clientId)),
              builder: (profile) => ClientMaintenanceBlock(
                profile: profile,
                onSeeExports: widget.onSeeExports,
                onMerge: () => widget.onMerge(profile),
                onSuppressed: widget.onSuppressed,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Quién es y cómo contactarla.
class _Identity extends StatelessWidget {
  const _Identity({required this.profile, required this.onEdit});

  final ClientProfile profile;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final birthDate = profile.birthDate;
    final notes = profile.internalNotes;
    final onEdit = this.onEdit;
    final facts = [
      (l10n.clientPhone, profile.phone),
      (l10n.clientEmail, profile.email),
      (l10n.clientDocument, profile.document),
      (
        l10n.clientBirth,
        birthDate == null ? null : DateFormat.yMMMMd(locale).format(birthDate),
      ),
    ];
    return Container(
      width: 380,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(right: BorderSide(color: AppColors.mist)),
      ),
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          Text(
            profile.fullName,
            style: text.headlineMedium?.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.clientSince(
              ClientWords.of(context).singularTitle,
              DateFormat.yMMMM(locale).format(profile.since),
            ),
            style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
          if (profile.tags.isNotEmpty) ...[
            const SizedBox(height: 16),
            TagChips(
              tags: [
                for (final tag in profile.tags)
                  (name: tag.name, color: tag.color),
              ],
            ),
          ],
          const SizedBox(height: 20),
          for (final (label, value) in facts)
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.labelSmall),
                    const SizedBox(height: 2),
                    Text(value, style: text.bodyLarge),
                  ],
                ),
              ),
          if (!profile.fullRegistration) ...[
            const SizedBox(height: 4),
            NoticeBanner(text: l10n.clientMissingData, blocking: false),
          ],
          if (notes != null && notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: const BoxDecoration(
                color: AppColors.stone,
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.clientNotes, style: text.labelSmall),
                  const SizedBox(height: 4),
                  Text(
                    notes,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.inkSoft,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (onEdit != null) ...[
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: onEdit,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
              child: Text(l10n.clientEdit),
            ),
          ],
        ],
      ),
    );
  }
}

/// Las alertas de su ficha clínica: qué dicen, para quien puede leerlas.
class _Alerts extends StatelessWidget {
  const _Alerts({required this.descriptions});

  /// Lo que dice cada una; vacío si no tiene; `null` si las tiene pero quien mira no puede
  /// leerlas.
  final List<String>? descriptions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final descriptions = this.descriptions;
    final warning = text.bodyLarge?.copyWith(color: AppColors.warning);
    if (descriptions == null) {
      return Text(l10n.clientAlertsHidden, style: warning);
    }
    if (descriptions.isEmpty) {
      return Text(l10n.clientNoAlerts, style: text.bodyLarge);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final description in descriptions)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              description,
              style: warning?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
      ],
    );
  }
}
