import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/ticket_text.dart';
import '../../../../core/ui/widgets/flow_top_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/client_visits.dart';
import '../../domain/model/clients_viewer.dart';
import '../../domain/model/clinical_record.dart';
import 'client_photos_view.dart';
import 'clinical_pieces.dart';
import 'record_block.dart';
import 'visit_state_tag.dart';

/// El detalle de una cita de la clienta: todo lo de ese día, junto. De cada servicio,
/// quién lo hizo, el consentimiento que firmó, lo que respondió a las preguntas del
/// tratamiento, la nota de la sesión y sus fotos; y de la cita, qué pasó con su
/// cuestionario de salud y cómo se cobró.
///
/// Cada cual ve lo suyo: lo clínico, quien puede leer la ficha clínica; lo firmado,
/// quien tiene permiso clínico; el cobro, quien lleva la caja. Lo clínico sale de la
/// ficha clínica ya pedida, que no se vuelve a pedir: cada consulta queda registrada.
class ClientVisitView extends ConsumerWidget {
  const ClientVisitView({
    required this.clientId,
    required this.clientName,
    required this.appointmentId,
    required this.viewer,
    required this.onClose,
    required this.onOpenPhoto,
    required this.onOpenDocument,
    super.key,
  });

  final String clientId;
  final String clientName;
  final String appointmentId;

  /// Quien tiene la sesión: de ello depende lo que ve de la cita.
  final ClientsViewer viewer;
  final VoidCallback onClose;

  /// Abre esa foto a pantalla completa.
  final ValueChanged<String> onOpenPhoto;

  /// Abre ese documento firmado a pantalla completa.
  final ValueChanged<SignedDocument> onOpenDocument;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final wanted = (clientId: clientId, appointmentId: appointmentId);
    final visit = ref.watch(clientVisitProvider(wanted));
    final loaded = visit.value;
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.arrow_back,
            tooltip: l10n.visitBack,
            onPressed: onClose,
            title: l10n.visitTitle,
            about: clientName,
          ),
          Expanded(
            child: loaded == null
                ? Center(
                    child: visit.hasError
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.visitLoadError, style: text.bodyLarge),
                              const SizedBox(height: 16),
                              OutlinedButton(
                                onPressed: () =>
                                    ref.invalidate(clientVisitProvider(wanted)),
                                child: Text(l10n.retry),
                              ),
                            ],
                          )
                        : const CircularProgressIndicator(),
                  )
                : _content(context, ref, loaded),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, ClientVisit visit) {
    final l10n = AppLocalizations.of(context);
    // Cada parte se pide por separado y solo a quien puede verla: si una falla, las
    // demás se siguen viendo.
    final record = viewer.readsClinicalRecord
        ? ref.watch(clinicalRecordProvider(clientId))
        : null;
    final documents = viewer.readsDocuments
        ? ref.watch(signedDocumentsProvider(clientId))
        : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 28, 40, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(visit: visit, currency: viewer.currency),
              for (final service in visit.services) ...[
                const SizedBox(height: 14),
                _ServiceCard(
                  appointmentId: visit.appointmentId,
                  service: service,
                  // El porqué de toda la cita ya se lee arriba; aquí, el de cada servicio.
                  notPerformedReason: visit.reason == null
                      ? service.notPerformedReason
                      : null,
                  record: record,
                  documents: documents,
                  withPhotos: viewer.clinicalPhotos,
                  onOpenPhoto: onOpenPhoto,
                  onOpenDocument: onOpenDocument,
                ),
              ],
              if (record != null) ...[
                const SizedBox(height: 14),
                RecordBlock(
                  title: l10n.visitQuestionnaire,
                  value: record,
                  builder: (record) => _Questionnaire(
                    answered: record.visitAnswers
                        .where(
                          (answered) =>
                              answered.appointmentId == visit.appointmentId &&
                              answered.kind != VisitAnswersKind.treatment,
                        )
                        .firstOrNull,
                    // El PDF del cuestionario que rellenó entero en esta cita.
                    document: documents?.value
                        ?.where(
                          (document) =>
                              !document.consent &&
                              document.appointmentId == visit.appointmentId,
                        )
                        .firstOrNull,
                    onOpenDocument: onOpenDocument,
                  ),
                ),
              ],
              // El cobro lo ve quien lleva la caja.
              if (viewer.frontDesk) ...[
                const SizedBox(height: 14),
                RecordBlock(
                  title: l10n.visitCharge,
                  value: ref.watch(visitSalesProvider(visit.appointmentId)),
                  builder: (sales) =>
                      _Charge(sales: sales, currency: viewer.currency),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Cuándo fue, en qué quedó y cuánto costó.
class _Header extends StatelessWidget {
  const _Header({required this.visit, required this.currency});

  final ClientVisit visit;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final at = visit.startsAt;
    final state = visitStateTag(l10n, visit);
    final day = DateFormat.yMMMMEEEEd(locale).format(at);
    // De la que no ocurrió: por qué, y quién lo apuntó y cuándo.
    final closedAt = visit.closedAt;
    final closedWhen = closedAt == null
        ? null
        : '${(closedAt.year == at.year ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale)).format(closedAt)}, '
              '${DateFormat.Hm(locale).format(closedAt)}';
    final closure = [
      if (visit.reason case final reason?) l10n.visitReason(reason),
      if (closedWhen != null)
        switch (visit.closedByName) {
          null => l10n.visitClosedAt(closedWhen),
          final name => l10n.visitClosedBy(name, closedWhen),
        },
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // Con mayúscula inicial: «Martes, 3 de noviembre de 2025».
                  '${day[0].toUpperCase()}${day.substring(1)}',
                  style: text.headlineMedium?.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat.Hm(locale).format(at),
                  style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
                ),
                if (closure.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    closure,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                  ),
                ],
              ],
            ),
          ),
          if (state case (final label, final tone)) ...[
            const SizedBox(width: 16),
            StatusTag(label, tone: tone),
          ],
          const SizedBox(width: 16),
          Text(
            moneyText(visit.total, currency),
            style: text.headlineMedium?.copyWith(fontSize: 22),
          ),
        ],
      ),
    );
  }
}

/// Un servicio de la cita, con lo que de él se guardó: su consentimiento, lo que respondió
/// a las preguntas del tratamiento, la nota de la sesión y las fotos.
class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.appointmentId,
    required this.service,
    required this.notPerformedReason,
    required this.record,
    required this.documents,
    required this.withPhotos,
    required this.onOpenPhoto,
    required this.onOpenDocument,
  });

  final String appointmentId;
  final VisitService service;

  /// Por qué no se realizó, si hay que decirlo aquí; `null` si se hizo o si el porqué es
  /// el de toda la cita.
  final String? notPerformedReason;

  /// Su ficha clínica; `null` si quien mira no puede leerla.
  final AsyncValue<ClinicalRecord>? record;

  /// Lo que ha firmado; `null` si quien mira no puede verlo.
  final AsyncValue<List<SignedDocument>>? documents;

  /// El centro hace fotos clínicas.
  final bool withPhotos;
  final ValueChanged<String> onOpenPhoto;
  final ValueChanged<SignedDocument> onOpenDocument;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final record = this.record;
    final documents = this.documents;
    final loadedRecord = record?.value;

    final consent = documents?.value
        ?.where(
          (document) => document.consent && document.lineId == service.lineId,
        )
        .firstOrNull;
    final answers = [
      for (final answered
          in loadedRecord?.visitAnswers ?? const <VisitAnswers>[])
        if (answered.kind == VisitAnswersKind.treatment &&
            answered.lineId == service.lineId)
          ...answered.answers,
    ];
    final note = loadedRecord?.notes
        .where((note) => note.lineId == service.lineId)
        .firstOrNull;
    final photos = [
      for (final photo in loadedRecord?.photos ?? const <SessionPhoto>[])
        if (withPhotos && photo.lineId == service.lineId) photo,
    ]..sort((a, b) => a.takenAt.compareTo(b.takenAt));

    final loading =
        (record != null && record.isLoading && !record.hasValue) ||
        (documents != null && documents.isLoading && !documents.hasValue);
    final failed =
        (record != null && record.hasError && !record.hasValue) ||
        (documents != null && documents.hasError && !documents.hasValue);
    // No firmó en esta cita porque lo cubría uno de otro día: se dice, y se abre ese.
    final covering = service.coveringConsent;
    final coveringDocument = covering == null
        ? null
        : documents?.value
              ?.where((document) => document.id == covering.documentId)
              .firstOrNull;
    final sections = <Widget>[
      if (consent == null && covering != null)
        _Section(
          label: l10n.visitConsent,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.visitConsentCovered(
                    DateFormat.yMMMd(locale).format(covering.signedOn),
                  ),
                  style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                ),
              ),
              if (coveringDocument != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => onOpenDocument(coveringDocument),
                  child: Text(l10n.documentOpen),
                ),
              ],
            ],
          ),
        ),
      if (consent != null)
        _Section(
          label: l10n.visitConsent,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  [
                    l10n.visitConsentSigned(
                      DateFormat.yMMMd(locale).format(consent.signedAt),
                    ),
                    if (consent.guardianName case final guardian?)
                      l10n.documentWithGuardian(guardian),
                  ].join(' · '),
                  style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                ),
              ),
              if (!consent.sealed) ...[
                const SizedBox(width: 12),
                StatusTag(l10n.documentUnsealed, tone: StatusTone.neutral),
              ],
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => onOpenDocument(consent),
                child: Text(l10n.documentOpen),
              ),
            ],
          ),
        ),
      if (answers.isNotEmpty)
        _Section(
          label: l10n.visitTreatmentAnswers,
          child: HealthAnswersList(answers: answers),
        ),
      if (note != null)
        _Section(
          label: l10n.visitNote,
          trailing: note.complete
              ? null
              : StatusTag(l10n.noteUnfinished, tone: StatusTone.attention),
          child: SessionNoteBody(note: note),
        ),
      if (photos.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PhotoMomentStrip(
                  label: l10n.photosBefore,
                  photos: [
                    for (final photo in photos)
                      if (photo.before) photo,
                  ],
                  onOpen: onOpenPhoto,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: PhotoMomentStrip(
                  label: l10n.photosAfter,
                  photos: [
                    for (final photo in photos)
                      if (!photo.before) photo,
                  ],
                  onOpen: onOpenPhoto,
                ),
              ),
            ],
          ),
        ),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  service.name,
                  style: text.titleMedium?.copyWith(
                    fontSize: 18,
                    color: service.performed ? null : AppColors.inkMuted,
                  ),
                ),
              ),
              if (!service.performed) ...[
                const SizedBox(width: 12),
                StatusTag(l10n.visitServiceNotDone, tone: StatusTone.inactive),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(l10n.visitWith(service.professionalName), style: muted),
          if (notPerformedReason case final reason?) ...[
            const SizedBox(height: 8),
            Text(
              l10n.visitReason(reason),
              style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
            ),
          ],
          ...sections,
          if (loading)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            )
          else if (failed)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(l10n.clientBlockError, style: muted),
            )
          // Quien puede ver algo, y no hay nada: se dice, para que no parezca que falta.
          else if (sections.isEmpty &&
              notPerformedReason == null &&
              (record != null || documents != null))
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(l10n.visitServiceNothing, style: muted),
            ),
        ],
      ),
    );
  }
}

/// Un apartado de un servicio: su rótulo y lo suyo.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child, this.trailing});

  final String label;
  final Widget child;

  /// Lo que acompaña al rótulo, a su derecha.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final trailing = this.trailing;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.mist)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: text.labelSmall),
              if (trailing != null) ...[const SizedBox(width: 10), trailing],
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Qué pasó con su cuestionario de salud en esta cita: lo rellenó entero, confirmó que
/// nada había cambiado, o no se le pidió.
class _Questionnaire extends StatelessWidget {
  const _Questionnaire({
    required this.answered,
    required this.document,
    required this.onOpenDocument,
  });

  final VisitAnswers? answered;

  /// El PDF firmado, si lo rellenó entero y quien mira puede verlo.
  final SignedDocument? document;
  final ValueChanged<SignedDocument> onOpenDocument;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final answered = this.answered;
    final document = this.document;
    if (answered == null) {
      return Text(
        l10n.visitQuestionnaireNone,
        style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
      );
    }
    if (answered.kind == VisitAnswersKind.noChange) {
      return Text(l10n.visitQuestionnaireNoChange, style: text.bodyLarge);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.visitQuestionnaireFull, style: text.bodyLarge),
            ),
            if (document != null)
              TextButton(
                onPressed: () => onOpenDocument(document),
                child: Text(l10n.documentOpen),
              ),
          ],
        ),
        if (answered.answers.isNotEmpty) ...[
          const SizedBox(height: 8),
          HealthAnswersList(answers: answered.answers),
        ],
      ],
    );
  }
}

/// Lo cobrado de la cita: su venta y, si lo tuvo, su adelanto, cada cual con su ticket,
/// cómo se pagó y su comprobante.
class _Charge extends StatelessWidget {
  const _Charge({required this.sales, required this.currency});

  final List<VisitSale> sales;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    if (sales.isEmpty) {
      return Text(l10n.visitChargeNone, style: muted);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, sale) in sales.indexed) ...[
          if (index > 0) const Divider(height: 20, color: AppColors.line),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        l10n.salesTicket(ticketText(sale.number)),
                        if (sale.deposit) l10n.visitChargeDeposit,
                      ].join(' · '),
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (sale.paymentMethods.isNotEmpty)
                          sale.paymentMethods.join(' + '),
                        l10n.salesSoldBy(sale.soldByName),
                      ].join(' · '),
                      style: muted,
                    ),
                    if (sale.documentName case final name?)
                      Text(name, style: muted),
                  ],
                ),
              ),
              if (sale.voided) ...[
                const SizedBox(width: 12),
                StatusTag(l10n.salesVoided, tone: StatusTone.critical),
              ],
              const SizedBox(width: 16),
              Text(
                moneyText(sale.total, currency),
                style: text.titleMedium?.copyWith(
                  color: sale.voided ? AppColors.inkMuted : null,
                  decoration: sale.voided ? TextDecoration.lineThrough : null,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
