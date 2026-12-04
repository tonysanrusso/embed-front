import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/client_words.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/phone_text.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/widgets/flow_top_bar.dart';
import '../../../../core/ui/widgets/initials_avatar.dart';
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
import 'client_visit_view.dart';
import 'clients_failure_text.dart';
import 'full_view.dart';
import 'record_block.dart';

/// Lo que se ve de una clienta a la derecha de sus datos.
enum _Tab { summary, clinical, photos, documents }

/// La ficha de una clienta: a la izquierda quién es, sus alertas, cómo contactarla y lo
/// que se hace con ella; a la derecha, su resumen: unas cifras de un vistazo, sus citas,
/// sus faltas, su saldo y lo que ha autorizado. Quien tiene permiso clínico tiene además
/// su ficha clínica y sus fotos, en pestañas. Cada cita se abre en su detalle
/// ([ClientVisitView]), desde el resumen, desde sus fotos o desde lo que firmó en ella.
///
/// Cada bloque se pide por separado: si uno falla, los demás se siguen viendo.
class ClientRecordView extends ConsumerStatefulWidget {
  const ClientRecordView({
    required this.clientId,
    required this.viewer,
    required this.onBack,
    required this.onEdit,
    required this.onBook,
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

  /// Le reserva una cita; `null` si quien tiene la sesión no puede.
  final ValueChanged<ClientProfile>? onBook;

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

  /// Lo que hace una administradora con la ficha está abierto.
  bool _maintenance = false;

  /// La cita cuyo detalle se está viendo; `null` si ninguna.
  String? _visitId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final clientId = widget.clientId;
    final profile = ref.watch(clientProfileProvider(clientId));
    final loaded = profile.value;
    final photoId = _photoId;
    final document = _document;
    final visitId = _visitId;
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
                            alerts: _alerts(),
                            onBook: switch (widget.onBook) {
                              null => null,
                              final book => () => book(loaded),
                            },
                            onEdit: switch (widget.onEdit) {
                              null => null,
                              final edit => () => edit(loaded),
                            },
                            // Exportar, fusionar y suprimir es cosa de una administradora.
                            onMaintenance: widget.viewer.admin
                                ? () => setState(() => _maintenance = true)
                                : null,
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
          if (_maintenance && loaded != null)
            Positioned.fill(
              child: _MaintenanceView(
                profile: loaded,
                onClose: () => setState(() => _maintenance = false),
                onSeeExports: widget.onSeeExports,
                onMerge: () {
                  setState(() => _maintenance = false);
                  widget.onMerge(loaded);
                },
                onSuppressed: widget.onSuppressed,
              ),
            ),
          // Debajo de la foto y del documento, que se abren también desde aquí.
          if (visitId != null && loaded != null)
            Positioned.fill(
              child: ClientVisitView(
                key: ValueKey(visitId),
                clientId: clientId,
                clientName: loaded.fullName,
                appointmentId: visitId,
                viewer: widget.viewer,
                onClose: () => setState(() => _visitId = null),
                onOpenPhoto: (photoId) => setState(() => _photoId = photoId),
                onOpenDocument: (document) =>
                    setState(() => _document = document),
              ),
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

  /// Sus alertas, para tenerlas delante en cualquier pestaña: lo que dicen, para quien
  /// puede leer la ficha clínica; para los demás, solo si las tiene (`null` dentro). Y
  /// en un centro sin ficha clínica no hay alertas de las que hablar.
  AsyncValue<List<String>?>? _alerts() {
    final viewer = widget.viewer;
    final clientId = widget.clientId;
    if (!viewer.clinicalRecord) {
      return null;
    }
    if (viewer.clinicalPermission) {
      return ref
          .watch(clinicalRecordProvider(clientId))
          .whenData(
            (record) => [for (final alert in record.alerts) alert.description],
          );
    }
    return ref
        .watch(clientHasAlertsProvider(clientId))
        .whenData((has) => has ? null : const []);
  }

  void _openVisit(String appointmentId) =>
      setState(() => _visitId = appointmentId);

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
              onOpenVisit: _openVisit,
            ),
            _Tab.documents => ClientDocumentsView(
              clientId: widget.clientId,
              onOpen: (document) => setState(() => _document = document),
              onOpenVisit: _openVisit,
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
    // Una columna y no una lista perezosa: son pocos bloques, y así están todos aunque
    // los de arriba ocupen la pantalla.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Glance(clientId: clientId, viewer: widget.viewer),
          const SizedBox(height: 14),
          ClientVisitsBlock(
            clientId: clientId,
            currency: widget.viewer.currency,
            onOpen: _openVisit,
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
        ],
      ),
    );
  }
}

/// Quién es, lo que hay que saber antes de atenderla, cómo contactarla y lo que se hace
/// con ella.
class _Identity extends StatelessWidget {
  const _Identity({
    required this.profile,
    required this.alerts,
    required this.onBook,
    required this.onEdit,
    required this.onMaintenance,
  });

  final ClientProfile profile;

  /// Sus alertas: lo que dicen; `null` dentro si las tiene pero quien mira no puede
  /// leerlas; `null` si el centro no lleva ficha clínica.
  final AsyncValue<List<String>?>? alerts;
  final VoidCallback? onBook;
  final VoidCallback? onEdit;
  final VoidCallback? onMaintenance;

  /// Los años que tiene hoy quien nació ese día.
  static int _age(DateTime birth, DateTime today) {
    final hadBirthday =
        today.month > birth.month ||
        (today.month == birth.month && today.day >= birth.day);
    return today.year - birth.year - (hadBirthday ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final birthDate = profile.birthDate;
    final notes = profile.internalNotes;
    final onBook = this.onBook;
    final onEdit = this.onEdit;
    final onMaintenance = this.onMaintenance;
    final alerts = this.alerts?.value;
    final contact = [
      (Icons.phone_outlined, l10n.clientPhone, phoneText(profile.phone)),
      (Icons.mail_outline, l10n.clientEmail, profile.email),
      (Icons.badge_outlined, l10n.clientDocument, profile.document),
      (
        Icons.cake_outlined,
        l10n.clientBirth,
        birthDate == null
            ? null
            : l10n.clientBirthAge(
                DateFormat.yMMMMd(locale).format(birthDate),
                _age(birthDate, DateTime.now()),
              ),
      ),
    ];
    return Container(
      width: 380,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(right: BorderSide(color: AppColors.mist)),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
        children: [
          Row(
            children: [
              InitialsAvatar(
                name: profile.fullName,
                size: 64,
                color: AppColors.accentTint,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: text.headlineMedium?.copyWith(
                        fontSize: 24,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.clientSince(
                        ClientWords.of(context).singularTitle,
                        DateFormat.yMMMM(locale).format(profile.since),
                      ),
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
          if (onBook != null || onEdit != null) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                if (onBook != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onBook,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Icon(Icons.event_available, size: 20),
                      label: Text(l10n.clientBook),
                    ),
                  ),
                if (onBook != null && onEdit != null) const SizedBox(width: 10),
                if (onEdit != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      label: Text(l10n.clientEdit),
                    ),
                  ),
              ],
            ),
          ],
          if (this.alerts != null && this.alerts!.hasValue) ...[
            const SizedBox(height: 20),
            _AlertsPanel(descriptions: alerts),
          ],
          const SizedBox(height: 22),
          for (final (icon, label, value) in contact)
            if (value != null && value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(icon, size: 20, color: AppColors.inkMuted),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: text.labelSmall),
                          const SizedBox(height: 2),
                          Text(value, style: text.bodyLarge),
                        ],
                      ),
                    ),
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
          if (onMaintenance != null) ...[
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: onMaintenance,
                icon: const Icon(Icons.admin_panel_settings_outlined, size: 20),
                label: Text(l10n.clientMaintenanceAction),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Sus alertas, siempre a la vista: lo que dicen, que no tiene, o que las tiene y quien
/// mira no puede leerlas.
class _AlertsPanel extends StatelessWidget {
  const _AlertsPanel({required this.descriptions});

  /// Lo que dice cada una; vacío si no tiene; `null` si las tiene pero quien mira no puede
  /// leerlas.
  final List<String>? descriptions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final descriptions = this.descriptions;
    if (descriptions != null && descriptions.isEmpty) {
      return Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 20,
            color: AppColors.inkMuted,
          ),
          const SizedBox(width: 10),
          Text(
            l10n.clientNoAlerts,
            style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
        ],
      );
    }
    final warning = text.bodyLarge?.copyWith(color: AppColors.warning);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: const BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.warning_amber_rounded,
              size: 22,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.clientAlertsTitle,
                  style: text.labelSmall?.copyWith(color: AppColors.warning),
                ),
                const SizedBox(height: 4),
                if (descriptions == null)
                  Text(l10n.clientAlertsHidden, style: warning)
                else
                  for (final description in descriptions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        description,
                        style: warning?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Unas cifras de la clienta, de un vistazo: las veces que ha venido, la última, la
/// próxima, su saldo a favor y sus faltas. Cada una se lee de su bloque: si una no
/// llega, las demás se ven.
class _Glance extends ConsumerWidget {
  const _Glance({required this.clientId, required this.viewer});

  final String clientId;
  final ClientsViewer viewer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    // Las mismas citas que pide su bloque al abrirse: se piden una vez.
    final visits = ref
        .watch(
          clientVisitsProvider((
            clientId: clientId,
            historyLimit: ClientVisitsBlock.firstHistory,
          )),
        )
        .value;
    final attendance = ref.watch(clientAttendanceProvider(clientId)).value;
    final credit = viewer.frontDesk
        ? ref.watch(clientCreditProvider(clientId)).value
        : null;
    final last = visits?.lastCompletedOn;
    final next = visits == null || visits.upcoming.isEmpty
        ? null
        : visits.upcoming.first.startsAt;
    final missedCount = attendance?.total;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Figure(
          label: l10n.clientGlanceVisits,
          value: visits == null ? null : '${visits.completed}',
        ),
        _Figure(
          label: l10n.clientGlanceLast,
          value: visits == null
              ? null
              : last == null
              ? l10n.clientGlanceNever
              : DateFormat.yMMMd(locale).format(last),
          muted: visits != null && last == null,
        ),
        _Figure(
          label: l10n.clientGlanceNext,
          value: visits == null
              ? null
              : next == null
              ? l10n.clientGlanceNone
              // Sin el día de la semana, para que quepa con su hora.
              : '${DateFormat.MMMd(locale).format(next)} · '
                    '${DateFormat.Hm(locale).format(next)}',
          muted: visits != null && next == null,
        ),
        if (viewer.frontDesk)
          _Figure(
            label: l10n.clientGlanceCredit,
            value: credit == null
                ? null
                : moneyText(credit.balance, viewer.currency),
            muted: credit != null && credit.balance <= 0,
          ),
        _Figure(
          label: l10n.clientGlanceMissed,
          value: missedCount == null ? null : '$missedCount',
          color: (missedCount ?? 0) > 0 ? AppColors.danger : null,
          last: true,
        ),
      ],
    );
  }
}

/// Una cifra del vistazo: qué es y cuánto. Mientras no llega, un guion.
class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    this.muted = false,
    this.color,
    this.last = false,
  });

  final String label;
  final String? value;

  /// Dice que no hay: va apagada.
  final bool muted;

  /// Un color propio, cuando la cifra avisa de algo.
  final Color? color;

  /// Es la última de la fila: no deja hueco a su derecha.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        margin: EdgeInsets.only(right: last ? 0 : 10),
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.labelSmall, maxLines: 1),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value ?? '—',
                style: text.headlineMedium?.copyWith(
                  fontSize: 20,
                  color:
                      color ??
                      (muted || value == null
                          ? AppColors.inkMuted
                          : AppColors.ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lo que una administradora hace con la ficha cuando la clienta ejerce sus derechos o
/// está repetida, aparte: se usa poco y no debe estorbar el día a día.
class _MaintenanceView extends StatelessWidget {
  const _MaintenanceView({
    required this.profile,
    required this.onClose,
    required this.onSeeExports,
    required this.onMerge,
    required this.onSuppressed,
  });

  final ClientProfile profile;
  final VoidCallback onClose;
  final VoidCallback onSeeExports;
  final VoidCallback onMerge;
  final VoidCallback onSuppressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.close,
            tooltip: l10n.clientMaintenanceClose,
            onPressed: onClose,
            title: l10n.clientMaintenanceAction,
            about: profile.fullName,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: RecordBlock(
                    title: l10n.clientMaintenanceTitle,
                    value: AsyncData(profile),
                    builder: (profile) => ClientMaintenanceBlock(
                      profile: profile,
                      onSeeExports: onSeeExports,
                      onMerge: onMerge,
                      onSuppressed: onSuppressed,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
