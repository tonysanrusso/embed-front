import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/payment.dart';
import '../../domain/model/payment_method.dart';
import '../../domain/model/payment_split.dart';
import '../../../../core/ui/amount_text.dart';
import 'cash_forms.dart';

/// Cómo paga: los métodos marcados y lo escrito para cada uno. Con uno solo se cobra todo
/// con él; con varios, se escribe lo de cada uno y el último se lleva el resto.
class SalePaymentForm extends ChangeNotifier {
  /// Con un solo método en efectivo, lo que entrega; vacío si entrega justo.
  final received = TextEditingController();
  final _amounts = <String, TextEditingController>{};
  final _operations = <String, TextEditingController>{};

  /// Los métodos marcados, en el orden en que se marcaron.
  final _picked = <String>[];
  bool _several = false;

  /// Se reparte entre varios métodos.
  bool get several => _several;

  /// Lo que se cobra con ese método cuando hay varios.
  TextEditingController amountOf(String methodId) =>
      _amounts.putIfAbsent(methodId, TextEditingController.new);

  /// El número de operación apuntado para ese método.
  TextEditingController operationOf(String methodId) =>
      _operations.putIfAbsent(methodId, TextEditingController.new);

  /// Los métodos con los que paga. Con uno solo, mientras no se elija es el primero del
  /// centro.
  List<PaymentMethod> chosen(List<PaymentMethod> methods) {
    final picked = [
      for (final id in _picked) ...methods.where((method) => method.id == id),
    ];
    if (_several) {
      return picked;
    }
    final only = picked.firstOrNull ?? methods.firstOrNull;
    return [?only];
  }

  /// Con uno solo, lo cambia; con varios, lo marca o lo desmarca.
  void pick(PaymentMethod method) {
    if (!_several) {
      _picked
        ..clear()
        ..add(method.id);
    } else if (!_picked.remove(method.id)) {
      _picked.add(method.id);
    }
    notifyListeners();
  }

  /// Pasa de pagar con uno a repartir entre varios, o al revés, sin perder el que estaba.
  void setSeveral(bool several, List<PaymentMethod> methods) {
    final current = chosen(methods).firstOrNull;
    _several = several;
    _picked
      ..clear()
      ..addAll([?current?.id]);
    notifyListeners();
  }

  /// Se ha escrito algo en alguno de sus campos.
  void touch() => notifyListeners();

  /// Con varios métodos, lo que se lleva el último: lo que se debe menos lo escrito.
  double rest(double due, List<PaymentMethod> chosen) => restAfter(due, [
    for (final method in chosen.take(chosen.isEmpty ? 0 : chosen.length - 1))
      parseAmount(amountOf(method.id).text),
  ]);

  /// Los pagos tal como se han dejado, o `null` si así aún no se puede cobrar: falta
  /// marcar un método, algún importe no vale o lo que entrega en efectivo no alcanza.
  List<Payment>? payments(double due, List<PaymentMethod> methods) {
    final chosen = this.chosen(methods);
    String? operation(PaymentMethod method) {
      final number = operationOf(method.id).text.trim();
      return method.takesOperationNumber && number.isNotEmpty ? number : null;
    }

    if (chosen.isEmpty) {
      return null;
    }
    if (chosen.length == 1) {
      final method = chosen.single;
      final handed = method.cash ? received.text.trim() : '';
      final cashReceived = handed.isEmpty ? null : parseAmount(handed);
      if (handed.isNotEmpty && (cashReceived == null || cashReceived < due)) {
        return null;
      }
      return [
        Payment(
          methodId: method.id,
          amount: due,
          cashReceived: cashReceived,
          operationNumber: operation(method),
        ),
      ];
    }
    final typed = [
      for (final method in chosen.take(chosen.length - 1))
        parseAmount(amountOf(method.id).text),
    ];
    final last = restAfter(due, typed);
    if (typed.any((amount) => amount == null || amount <= 0) || last <= 0) {
      return null;
    }
    return [
      for (final (index, method) in chosen.indexed)
        Payment(
          methodId: method.id,
          amount: index < typed.length ? typed[index]! : last,
          operationNumber: operation(method),
        ),
    ];
  }

  @override
  void dispose() {
    received.dispose();
    for (final controller in [..._amounts.values, ..._operations.values]) {
      controller.dispose();
    }
    super.dispose();
  }
}

/// Cómo paga, en el cobro: los métodos del centro y lo que hay que escribir de cada uno.
class SalePaymentSection extends StatelessWidget {
  const SalePaymentSection({
    required this.form,
    required this.methods,
    required this.due,
    required this.currency,
    super.key,
  });

  final SalePaymentForm form;
  final List<PaymentMethod> methods;

  /// Lo que queda por cobrar.
  final double due;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final chosen = form.chosen(methods);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.salePayWith, style: text.labelSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in methods)
              OptionButton(
                label: option.name,
                selected: chosen.any((method) => method.id == option.id),
                pill: true,
                onTap: () => form.pick(option),
              ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => form.setSeveral(!form.several, methods),
            child: Text(form.several ? l10n.saleSingle : l10n.saleSeveral),
          ),
        ),
        if (form.several && chosen.length < 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l10n.saleSplitHint,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ),
        if (chosen.length == 1)
          ..._single(l10n, text, chosen.single)
        else
          ..._parts(l10n, text, chosen),
      ],
    );
  }

  /// Un solo método: en efectivo, lo que entrega y el vuelto; con los demás, el número
  /// de operación.
  List<Widget> _single(
    AppLocalizations l10n,
    TextTheme text,
    PaymentMethod method,
  ) {
    if (!method.cash) {
      return [
        if (method.takesOperationNumber)
          _operationField(method, l10n.saleOperationNumber),
      ];
    }
    final received = parseAmount(form.received.text);
    final short =
        form.received.text.trim().isNotEmpty &&
        (received == null || received < due);
    return [
      AmountField(
        controller: form.received,
        label: l10n.saleCashReceived,
        helperText: l10n.saleCashExactHint,
        onChanged: (_) => form.touch(),
        errorText: short ? l10n.saleCashShort : null,
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.saleChange,
              style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
            ),
          ),
          Text(
            // El vuelto definitivo lo da el servidor al cobrar; este es para ir
            // contándolo mientras tanto.
            moneyText(
              received == null || received < due ? 0 : received - due,
              currency,
            ),
            style: text.headlineMedium?.copyWith(fontSize: 26),
          ),
        ],
      ),
    ];
  }

  /// Varios métodos: lo de cada uno, y el último con el resto.
  List<Widget> _parts(
    AppLocalizations l10n,
    TextTheme text,
    List<PaymentMethod> chosen,
  ) {
    final rest = form.rest(due, chosen);
    return [
      for (final (index, method) in chosen.indexed) ...[
        Row(
          children: [
            SizedBox(
              width: 124,
              child: Text(method.name, style: text.titleMedium),
            ),
            Expanded(
              child: index < chosen.length - 1
                  ? AmountField(
                      controller: form.amountOf(method.id),
                      label: l10n.salePartAmount,
                      onChanged: (_) => form.touch(),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.saleRest,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ),
                        Text(
                          moneyText(rest < 0 ? 0 : rest, currency),
                          style: text.headlineMedium?.copyWith(fontSize: 24),
                        ),
                      ],
                    ),
            ),
          ],
        ),
        if (method.takesOperationNumber) ...[
          const SizedBox(height: 8),
          _operationField(method, l10n.saleOperationNumberOf(method.name)),
        ],
        const SizedBox(height: 14),
      ],
      if (rest <= 0)
        Text(
          l10n.saleSplitOver,
          style: text.bodyMedium?.copyWith(color: AppColors.danger),
        ),
    ];
  }

  Widget _operationField(PaymentMethod method, String label) => TextField(
    controller: form.operationOf(method.id),
    maxLength: 60,
    decoration: InputDecoration(labelText: label, counterText: ''),
  );
}
