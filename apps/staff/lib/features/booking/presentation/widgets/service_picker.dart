import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/widgets/initials_avatar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/booking_ports.dart';
import '../../domain/model/booking_catalog.dart';
import '../../domain/model/booking_failure.dart';
import '../../domain/model/booking_line.dart';
import '../../domain/model/booking_professional.dart';
import '../../domain/model/service_choices.dart';
import '../../domain/model/service_option.dart';
import '../../domain/model/variant_option.dart';
import '../booking_messages.dart';

/// Panel lateral para elegir un servicio de la cita: qué servicio, en qué variante si las
/// tiene, y con quién.
///
/// Pregunta solo lo que hace falta: si el servicio no tiene variantes y solo lo hace una
/// persona, con tocar el servicio basta. Al cambiar uno ya puesto se abre en él y se
/// pregunta siempre: se quiere cambiar algo, aunque no haya más que elegir.
class ServicePicker extends ConsumerStatefulWidget {
  const ServicePicker({
    required this.catalog,
    required this.onPicked,
    required this.onClose,
    this.initial,
    this.preferred,
    this.anonymous = false,
    super.key,
  });

  final BookingCatalog catalog;

  /// Con quién se quiere la cita, porque se abrió desde su columna de la agenda. Si hace
  /// el servicio que se añade, queda puesta sin preguntar; al cambiar un servicio ya
  /// puesto se pregunta siempre.
  final BookingProfessional? preferred;

  /// Es para alguien de paso, sin ficha: los servicios que piden ficha no se ofrecen.
  final bool anonymous;

  /// El servicio que se está cambiando; `null` si se añade uno nuevo.
  final BookingLine? initial;
  final ValueChanged<BookingLine> onPicked;
  final VoidCallback onClose;

  @override
  ConsumerState<ServicePicker> createState() => _ServicePickerState();
}

class _ServicePickerState extends ConsumerState<ServicePicker> {
  late ServiceOption? _service = widget.initial?.service;
  late VariantOption? _variant = widget.initial?.variant;

  /// El servicio se ha tocado en este panel; el que ya traía al cambiarlo, no.
  bool _tapped = false;

  List<BookingProfessional> _enabled(ServiceChoices choices) => [
    for (final professional in widget.catalog.professionals)
      if (choices.professionalIds.contains(professional.id)) professional,
  ];

  /// Con quién queda el servicio sin preguntarlo, o `null` si hay que preguntar: quien
  /// se quería, si lo hace, o la única persona que lo hace.
  BookingProfessional? _obvious(List<BookingProfessional> enabled) {
    final preferred = widget.preferred;
    if (widget.initial == null &&
        preferred != null &&
        enabled.any((one) => one.id == preferred.id)) {
      return preferred;
    }
    return enabled.length == 1 ? enabled.single : null;
  }

  void _pick(ServiceOption service, BookingProfessional professional) =>
      widget.onPicked(
        BookingLine(
          service: service,
          variant: _variant,
          professional: professional,
        ),
      );

  /// Sin variantes, y con una sola persona que lo haga o con quien ya se quería, no hay
  /// nada que preguntar: queda elegido. Dice si lo ha elegido.
  bool _pickObvious(ServiceOption service, ServiceChoices choices) {
    if (choices.variants.isNotEmpty) {
      return false;
    }
    final obvious = _obvious(_enabled(choices));
    if (obvious == null) {
      return false;
    }
    _pick(service, obvious);
    return true;
  }

  /// Se toca un servicio de la lista. Si ya se sabe con quién y no hay nada que preguntar,
  /// queda elegido; si no, se pregunta en cuanto llegan sus opciones.
  void _tap(ServiceOption service) {
    final known = ref.read(serviceChoicesProvider(service.id)).value;
    if (known != null && _pickObvious(service, known)) {
      return;
    }
    setState(() {
      _service = service;
      _tapped = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final service = _service;

    if (service != null && _tapped) {
      ref.listen(serviceChoicesProvider(service.id), (_, next) {
        final choices = next.value;
        if (choices != null) {
          _pickObvious(service, choices);
        }
      });
    }

    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: l10n.bookingClosePicker,
            child: GestureDetector(
              onTap: widget.onClose,
              child: const ColoredBox(
                color: Color(0x66222120),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
        // Material propio: las filas pintan sobre él su respuesta al toque.
        Material(
          color: AppColors.white,
          child: Container(
            width: 480,
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (service != null)
                      IconButton(
                        onPressed: () => setState(() {
                          _service = null;
                          _variant = null;
                          _tapped = false;
                        }),
                        tooltip: l10n.bookingPickService,
                        icon: const Icon(Icons.chevron_left),
                      ),
                    Expanded(
                      child: Text(
                        service?.name ?? l10n.bookingAddService,
                        style: text.headlineMedium?.copyWith(fontSize: 22),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onClose,
                      tooltip: l10n.bookingClosePicker,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: service == null
                      ? _services(l10n, text)
                      : _choices(l10n, text, service),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _services(AppLocalizations l10n, TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(l10n.bookingPickService, style: text.labelSmall),
      const SizedBox(height: 10),
      Expanded(
        child: ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: widget.catalog.services.length,
          separatorBuilder: (_, _) =>
              const Divider(height: 1, color: AppColors.mist),
          itemBuilder: (context, index) {
            final service = widget.catalog.services[index];
            final minutes = service.durationMinutes;
            final needsRecord = widget.anonymous && !service.walkInAllowed;
            return ListTile(
              key: ValueKey(service.id),
              enabled: !needsRecord,
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              minTileHeight: 64,
              title: Text(
                service.name,
                style: needsRecord
                    ? text.titleMedium?.copyWith(color: AppColors.inkMuted)
                    : text.titleMedium,
              ),
              subtitle: needsRecord
                  ? Text(l10n.walkInNeedsRecord, style: text.bodyMedium)
                  : minutes == null
                  ? null
                  : Text(durationText(l10n, minutes), style: text.bodyMedium),
              trailing: Text(
                moneyText(service.basePrice, service.currency),
                style: text.bodyLarge?.copyWith(
                  color: AppColors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              onTap: () => _tap(service),
            );
          },
        ),
      ),
    ],
  );

  Widget _choices(
    AppLocalizations l10n,
    TextTheme text,
    ServiceOption service,
  ) {
    final choices = ref.watch(serviceChoicesProvider(service.id));
    return choices.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Align(
        alignment: Alignment.topCenter,
        child: NoticeBanner(
          text: error is BookingFailure
              ? bookingFailureText(l10n, error)
              : l10n.errorUnexpected,
        ),
      ),
      data: (choices) {
        final enabled = _enabled(choices);
        final needsVariant = choices.variants.isNotEmpty && _variant == null;
        final preferred = widget.preferred;
        // Se abrió desde la columna de alguien que no hace este servicio: se dice, para
        // que no extrañe que se pregunte.
        final preferredCannot =
            widget.initial == null &&
            preferred != null &&
            enabled.isNotEmpty &&
            enabled.every((one) => one.id != preferred.id);
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            if (choices.variants.isNotEmpty) ...[
              Text(l10n.bookingPickVariant, style: text.labelSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final variant in choices.variants)
                    _VariantChip(
                      key: ValueKey(variant.id),
                      label: variant.name,
                      selected: _variant?.id == variant.id,
                      onTap: () {
                        setState(() => _variant = variant);
                        // Elegida la variante, quien se quería queda puesta.
                        if (widget.initial == null &&
                            preferred != null &&
                            enabled.any((one) => one.id == preferred.id)) {
                          _pick(service, preferred);
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: 24),
            ],
            // Hasta que no se elige la variante, las profesionales se ven apagadas: así
            // se entiende qué toca primero.
            Opacity(
              opacity: needsVariant ? 0.4 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.bookingPickProfessional, style: text.labelSmall),
                  const SizedBox(height: 6),
                  if (preferredCannot)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 6),
                      child: Text(
                        l10n.bookingPreferredCannot(preferred.fullName),
                        style: text.bodyMedium,
                      ),
                    ),
                  if (enabled.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(l10n.bookingNobody, style: text.bodyLarge),
                    ),
                  for (final professional in enabled)
                    ListTile(
                      key: ValueKey(professional.id),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      minTileHeight: 64,
                      enabled: !needsVariant,
                      leading: InitialsAvatar(
                        name: professional.fullName,
                        size: 40,
                      ),
                      title: Text(
                        professional.fullName,
                        style: text.titleMedium,
                      ),
                      onTap: () => _pick(service, professional),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Una variante del servicio. La elegida se pinta con el acento, como una hora elegida.
class _VariantChip extends StatelessWidget {
  const _VariantChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.accent : AppColors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.line,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.white : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
