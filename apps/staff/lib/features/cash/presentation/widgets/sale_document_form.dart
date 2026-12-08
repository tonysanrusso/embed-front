import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/add_button.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/sale_document.dart';

/// Lo escrito de quien compra: como persona o como contribuyente.
class _BuyerFields {
  /// El tipo de documento elegido; `null` mientras vale el primero de los que se ofrecen.
  String? typeCode;
  final number = TextEditingController();
  final name = TextEditingController();
  final address = TextEditingController();

  /// Pone lo que ya se sabe de la clienta, si aún no se ha escrito nada.
  void fill(Buyer? known) {
    if (known == null ||
        number.text.isNotEmpty ||
        name.text.isNotEmpty ||
        address.text.isNotEmpty) {
      return;
    }
    typeCode = known.documentType;
    number.text = known.documentNumber;
    name.text = known.name;
    address.text = known.address;
  }

  void dispose() {
    number.dispose();
    name.dispose();
    address.dispose();
  }
}

/// El comprobante del cobro: cuál se da y, si hace falta o se quiere, quién compra. Sale
/// elegido el que el país propone: a nombre de la clienta si tiene ficha (con su documento
/// si lo tiene), y sin datos de nadie si es de paso.
class SaleDocumentForm extends ChangeNotifier {
  final _person = _BuyerFields();
  final _taxpayer = _BuyerFields();

  /// El comprobante elegido; `null` mientras vale el que el país propone.
  String? _typeCode;

  /// Se sabe quién es: la venta es de una clienta con ficha.
  bool _known = false;

  /// Se decidió a mano si un comprobante que no pide nada lleva sus datos; `null` mientras
  /// vale lo de siempre: los lleva si se sabe quién es.
  bool? _namedChoice;

  /// Se están escribiendo sus datos, en vez de verlos en una línea.
  bool _editing = false;

  /// Se ofrecen otros documentos además del primero (en Perú, CE o pasaporte además del
  /// DNI). Casi nunca hace falta: por eso no se enseñan de entrada.
  bool _otherDocuments = false;

  /// En un comprobante que no pide nada de quien compra, se ponen sus datos igualmente.
  bool get named => _namedChoice ?? _known;

  /// Sus datos se escriben en campos; si no, se ven en una línea.
  bool get editing => _editing || !_known;

  bool get otherDocuments => _otherDocuments;

  SaleDocumentType? type(DocumentOptions options) =>
      options.types.where((type) => type.code == _typeCode).firstOrNull ??
      options.preferred;

  void pick(SaleDocumentType type) {
    _typeCode = type.code;
    notifyListeners();
  }

  /// Pone o quita sus datos. Al ponerlos a mano se escriben en campos.
  void setNamed(bool named) {
    _namedChoice = named;
    _editing = named;
    notifyListeners();
  }

  void showOtherDocuments() {
    _otherDocuments = true;
    notifyListeners();
  }

  /// Lo que ya se sabe de la clienta llega escrito, sin pisar lo que se haya puesto.
  void prefill(BuyerHints hints) {
    _known = _known || hints.person != null;
    _person.fill(hints.person);
    _taxpayer.fill(hints.taxpayer);
    notifyListeners();
  }

  /// Se ha escrito algo en alguno de sus campos.
  void touch() => notifyListeners();

  _BuyerFields _fields(BuyerNeed need) =>
      need == BuyerNeed.taxpayer ? _taxpayer : _person;

  /// El tipo de documento de quien compra: el elegido si se ofrece, o el primero.
  BuyerDocumentType? buyerType(DocumentOptions options, BuyerNeed need) {
    final offered = options.buyerTypesFor(need);
    final code = _fields(need).typeCode?.toUpperCase();
    return offered
            .where((type) => type.code.toUpperCase() == code)
            .firstOrNull ??
        offered.firstOrNull;
  }

  void pickBuyerType(BuyerNeed need, BuyerDocumentType type) {
    _fields(need).typeCode = type.code;
    notifyListeners();
  }

  /// Quien compra tal como se ha dejado; `null` si no se ponen sus datos.
  Buyer? _buyer(DocumentOptions options, BuyerNeed need) {
    if (need == BuyerNeed.none && !named) {
      return null;
    }
    final fields = _fields(need);
    final number = fields.number.text.trim();
    return Buyer(
      documentType: number.isEmpty ? null : buyerType(options, need)?.code,
      documentNumber: number,
      name: fields.name.text.trim(),
      address: need == BuyerNeed.taxpayer ? fields.address.text.trim() : '',
    );
  }

  /// El comprobante para una venta de ese total, y si ya tiene lo que pide de quien
  /// compra. Mientras no se sabe qué puede dar el centro no se elige ninguno: el servidor
  /// da el que el país propone.
  ({bool ready, SaleDocument? document}) chosen(
    DocumentOptions? options,
    double total,
  ) {
    final type = options == null ? null : this.type(options);
    if (options == null || type == null) {
      return (ready: true, document: null);
    }
    final need = type.needFor(total);
    final buyer = _buyer(options, need);
    return (
      ready: (buyer ?? const Buyer()).covers(need),
      document: SaleDocument(
        typeCode: type.code,
        buyer: buyer == null || buyer.blank ? null : buyer,
      ),
    );
  }

  @override
  void dispose() {
    _person.dispose();
    _taxpayer.dispose();
    super.dispose();
  }
}

/// El comprobante, en el cobro: los que el centro puede dar y los datos de quien compra
/// cuando el elegido los pide o cuando se quieren poner.
class SaleDocumentSection extends StatelessWidget {
  const SaleDocumentSection({
    required this.form,
    required this.options,
    required this.total,
    required this.currency,
    super.key,
  });

  final SaleDocumentForm form;
  final DocumentOptions options;

  /// El total de la venta: de él depende lo que pide el comprobante.
  final double total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final type = form.type(options);
    if (type == null) {
      return const SizedBox.shrink();
    }
    final need = type.needFor(total);
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.saleDocument, style: text.labelSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options.types)
              OptionButton(
                label: option.name,
                selected: option.code == type.code,
                pill: true,
                onTap: () => form.pick(option),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (need == BuyerNeed.none && !form.named)
          Row(
            children: [
              Text(l10n.saleBuyerNone, style: muted),
              const SizedBox(width: 12),
              AddButton(
                label: l10n.saleBuyerAdd,
                onPressed: () => form.setNamed(true),
              ),
            ],
          )
        // De una clienta con ficha basta una línea: a nombre de quién va.
        else if (need == BuyerNeed.none && !form.editing)
          Row(
            children: [
              Flexible(
                child: Text(
                  l10n.saleBuyerFor(_summary(need)),
                  style: text.bodyMedium,
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: () => form.setNamed(false),
                child: Text(l10n.saleBuyerRemove),
              ),
            ],
          )
        else ...[
          if (need != BuyerNeed.none)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                need == BuyerNeed.taxpayer
                    ? l10n.saleBuyerTaxpayerHint(type.name)
                    : l10n.saleBuyerIdentityHint(
                        type.name,
                        moneyText(type.identityAbove ?? 0, currency),
                      ),
                style: muted,
              ),
            ),
          ..._buyer(l10n, need),
          if (need == BuyerNeed.none)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => form.setNamed(false),
                child: Text(l10n.saleBuyerRemove),
              ),
            ),
        ],
      ],
    );
  }

  /// Quien compra, en una línea: su nombre y, si se tiene, su documento.
  String _summary(BuyerNeed need) {
    final fields = form._fields(need);
    final number = fields.number.text.trim();
    final type = form.buyerType(options, need)?.code;
    return [
      if (fields.name.text.trim().isNotEmpty) fields.name.text.trim(),
      if (number.isNotEmpty) [?type, number].join(' '),
    ].join(' · ');
  }

  List<Widget> _buyer(AppLocalizations l10n, BuyerNeed need) {
    final fields = form._fields(need);
    final offered = options.buyerTypesFor(need);
    final chosen = form.buyerType(options, need);
    // Los otros documentos de persona solo se ven si se piden, o si ya se usa uno.
    final choosing =
        need == BuyerNeed.taxpayer ||
        form.otherDocuments ||
        chosen?.code != offered.firstOrNull?.code;
    return [
      if (offered.length > 1 && choosing) ...[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in offered)
              OptionButton(
                label: option.code,
                selected: option.code == chosen?.code,
                pill: true,
                onTap: () => form.pickBuyerType(need, option),
              ),
          ],
        ),
        const SizedBox(height: 10),
      ] else
        const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 230,
            child: TextField(
              controller: fields.number,
              maxLength: 20,
              keyboardType: chosen?.digitsOnly ?? false
                  ? TextInputType.number
                  : TextInputType.text,
              onChanged: (_) => form.touch(),
              decoration: InputDecoration(
                labelText: need == BuyerNeed.none
                    ? l10n.saleBuyerNumberOptional(chosen?.code ?? '')
                    : l10n.saleBuyerNumber(chosen?.code ?? ''),
                counterText: '',
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: fields.name,
              maxLength: 200,
              onChanged: (_) => form.touch(),
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: need == BuyerNeed.taxpayer
                    ? l10n.saleBuyerLegalName
                    : l10n.saleBuyerName,
                counterText: '',
              ),
            ),
          ),
        ],
      ),
      if (offered.length > 1 && !choosing)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: form.showOtherDocuments,
            child: Text(l10n.saleBuyerOtherDocument),
          ),
        ),
      if (need == BuyerNeed.taxpayer) ...[
        const SizedBox(height: 10),
        TextField(
          controller: fields.address,
          maxLength: 300,
          onChanged: (_) => form.touch(),
          decoration: InputDecoration(
            labelText: l10n.saleBuyerAddress,
            counterText: '',
          ),
        ),
      ],
    ];
  }
}
