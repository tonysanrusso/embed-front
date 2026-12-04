import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/cash_ports.dart';
import '../../domain/model/sale_extras.dart';

/// Lo que va dentro de una tarjeta blanca del cobro.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: child,
    ),
  );
}

/// Una fila que se toca, con algo a su derecha.
class _Row extends StatelessWidget {
  const _Row({required this.title, required this.onTap, this.trailing});

  final String title;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final trailing = this.trailing;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.only(right: 12),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.mist)),
        ),
        child: Row(
          children: [
            Expanded(child: Text(title, style: text.bodyLarge)),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              Text(trailing, style: text.titleMedium),
            ],
          ],
        ),
      ),
    );
  }
}

/// Añade al cobro de una cita un servicio que se le hizo sin estar reservado: cuál, su
/// variante si tiene, y quién lo hizo. Queda también en la agenda, ya finalizado.
class ExtraServiceCard extends ConsumerStatefulWidget {
  const ExtraServiceCard({
    required this.currency,
    required this.onAdd,
    super.key,
  });

  final String currency;

  /// `null` mientras no se puede cambiar la venta.
  final void Function(
    String serviceId,
    String? variantId,
    String professionalId,
  )?
  onAdd;

  @override
  ConsumerState<ExtraServiceCard> createState() => _ExtraServiceCardState();
}

class _ExtraServiceCardState extends ConsumerState<ExtraServiceCard> {
  bool _open = false;
  ExtraService? _service;
  String? _variantId;

  void _close() => setState(() {
    _open = false;
    _service = null;
    _variantId = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    if (!_open) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: () => setState(() => _open = true),
          child: Text(l10n.saleExtraAdd),
        ),
      );
    }
    final service = _service;
    final onAdd = widget.onAdd;
    final header = Row(
      children: [
        Expanded(
          child: Text(
            service == null ? l10n.saleExtraTitle : service.name.toUpperCase(),
            style: text.labelSmall,
          ),
        ),
        TextButton(onPressed: _close, child: Text(l10n.saleProductsClose)),
      ],
    );
    if (service == null) {
      final services = ref.watch(extraServicesProvider);
      return _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Text(l10n.saleExtraAbout, style: muted),
            const SizedBox(height: 8),
            if (services.hasError && !services.hasValue)
              Text(l10n.saleExtraLoadError, style: muted)
            else if (!services.hasValue)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              for (final option in services.requireValue)
                _Row(
                  title: option.name,
                  trailing: moneyText(option.price, widget.currency),
                  onTap: () => setState(() => _service = option),
                ),
          ],
        ),
      );
    }
    final choices = ref.watch(extraChoicesProvider(service.id));
    final loaded = choices.value;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (choices.hasError && loaded == null)
            Text(l10n.saleExtraLoadError, style: muted)
          else if (loaded == null)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            if (loaded.variants.isNotEmpty) ...[
              Text(l10n.saleExtraVariant, style: muted),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final variant in loaded.variants)
                    OptionButton(
                      pill: true,
                      label: variant.name,
                      selected: _variantId == variant.id,
                      onTap: () => setState(() => _variantId = variant.id),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            Text(l10n.saleExtraWho, style: muted),
            const SizedBox(height: 8),
            if (loaded.professionals.isEmpty)
              Text(l10n.saleExtraNobody, style: muted)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final professional in loaded.professionals)
                    OptionButton(
                      pill: true,
                      label: professional.name,
                      selected: false,
                      // Con variantes, primero hay que decir cuál.
                      onTap:
                          onAdd == null ||
                              (loaded.variants.isNotEmpty && _variantId == null)
                          ? null
                          : () {
                              onAdd(service.id, _variantId, professional.id);
                              _close();
                            },
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

/// De quién es una venta rápida, arriba del todo: «De paso» o el nombre de la clienta.
/// Mientras se prepara se elige, se cambia o se quita; cobrada, solo se le pone a alguien
/// si era de paso. Ser de alguien la lleva a su historial y deja usar su saldo a favor.
class SaleClientCard extends ConsumerStatefulWidget {
  const SaleClientCard({
    required this.clientName,
    required this.editable,
    required this.onAssign,
    super.key,
  });

  /// De quién es; `null` si es de paso.
  final String? clientName;

  /// Aún se prepara: se puede cambiar de clienta o dejarla de paso.
  final bool editable;

  /// La pone a nombre de esa ficha, o la deja de paso con `null`. `null` mientras no se
  /// puede tocar.
  final ValueChanged<String?>? onAssign;

  @override
  ConsumerState<SaleClientCard> createState() => _SaleClientCardState();
}

class _SaleClientCardState extends ConsumerState<SaleClientCard> {
  /// Con menos letras, la búsqueda no dice nada.
  static const _minLetters = 2;

  bool _searching = false;
  String _text = '';

  void _stopSearching() => setState(() {
    _searching = false;
    _text = '';
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final onAssign = widget.onAssign;
    final name = widget.clientName;
    final children = <Widget>[
      Row(
        children: [
          Expanded(
            child: Text(
              _searching ? l10n.saleClientTitle : l10n.saleClientCard,
              style: text.labelSmall,
            ),
          ),
          if (_searching)
            TextButton(
              onPressed: _stopSearching,
              child: Text(l10n.saleClientCancel),
            ),
        ],
      ),
    ];
    if (!_searching) {
      // Cobrada y ya de alguien, no se cambia: solo se ve de quién es.
      final canPick = name == null || widget.editable;
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 6, right: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: name == null
                    ? AppColors.mist
                    : AppColors.accentTint,
                child: Icon(
                  name == null ? Icons.person_outline : Icons.person,
                  color: name == null ? AppColors.inkMuted : AppColors.ink,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name ?? l10n.saleClientWalkIn,
                      style: text.titleMedium,
                    ),
                    if (name == null) ...[
                      const SizedBox(height: 2),
                      Text(l10n.saleClientWalkInHint, style: muted),
                    ],
                  ],
                ),
              ),
              if (canPick) ...[
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: onAssign == null
                      ? null
                      : () => setState(() => _searching = true),
                  child: Text(
                    name == null
                        ? l10n.saleClientAssign
                        : l10n.saleClientChange,
                  ),
                ),
              ],
              if (name != null && widget.editable) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: onAssign == null ? null : () => onAssign(null),
                  child: Text(l10n.saleClientRemove),
                ),
              ],
            ],
          ),
        ),
      );
    } else {
      final wanted = _text.trim();
      final found = wanted.length < _minLetters
          ? null
          : ref.watch(saleClientsProvider(wanted));
      children.add(
        Padding(
          padding: const EdgeInsets.only(right: 12, bottom: 8),
          child: TextField(
            autofocus: true,
            onChanged: (value) => setState(() => _text = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: l10n.saleClientSearch,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
      );
      if (found != null) {
        if (found.hasError && !found.hasValue) {
          children.add(Text(l10n.saleClientSearchError, style: muted));
        } else if (found.value case final clients?) {
          if (clients.isEmpty) {
            children.add(Text(l10n.saleClientNone, style: muted));
          }
          for (final client in clients) {
            children.add(
              _Row(
                title: client.name,
                trailing: client.phone,
                onTap: onAssign == null
                    ? null
                    : () {
                        onAssign(client.id);
                        _stopSearching();
                      },
              ),
            );
          }
        }
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 14),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
