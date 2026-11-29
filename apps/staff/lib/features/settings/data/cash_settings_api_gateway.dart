import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/accepted_method.dart';
import '../domain/model/cash_rules.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/cash_settings_gateway.dart';
import 'settings_guard.dart';

/// Lo que el centro configura de su caja, contra la API del back.
class CashSettingsApiGateway implements CashSettingsGateway {
  const CashSettingsApiGateway(this._client);

  static const _reasons = {'ERR-CTR-4223': SettingsFailureReason.invalid};

  final ApiClient _client;

  @override
  Future<CashRules> rules() => guardSettings(() async {
    final rules = await _client.send(
      (api) => api.getAppCenterApi().getCashRules(),
    );
    return _rules(rules);
  });

  @override
  Future<CashRules> saveRules(CashRules rules) => guardSettings(() async {
    final saved = await _client.send(
      (api) => api.getAppCenterApi().updateCashRules(
        cashRules: dto.CashRules(
          discountLimitPercent: rules.discountLimitPercent,
          lateCancellationPolicy: switch (rules.lateDeposit) {
            LateDepositPolicy.retain => dto.LateCancellationPolicy.RETAIN,
            LateDepositPolicy.credit => dto.LateCancellationPolicy.CREDIT,
          },
          creditExpiryMonths: rules.creditExpiryMonths,
        ),
      ),
    );
    return _rules(saved);
  }, reasons: _reasons);

  @override
  Future<List<AcceptedMethod>> methods() => guardSettings(() async {
    final methods = await _client.send(
      (api) => api.getAppCenterApi().listPaymentMethods(),
    );
    return [
      for (final method in [
        ...methods,
      ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
        AcceptedMethod(
          id: method.id,
          name: method.name,
          enabled: method.enabled,
        ),
    ];
  });

  @override
  Future<void> setMethod(String methodId, {required bool enabled}) =>
      guardSettings(() async {
        await _client.send(
          (api) => api.getAppCenterApi().updatePaymentMethod(
            id: methodId,
            paymentMethodUpdateRequest: dto.PaymentMethodUpdateRequest(
              enabled: enabled,
            ),
          ),
        );
      }, reasons: _reasons);

  @override
  Future<void> orderMethods(List<String> methodIds) => guardSettings(() async {
    await _client.send(
      (api) => api.getAppCenterApi().orderPaymentMethods(
        paymentMethodOrderRequest: dto.PaymentMethodOrderRequest(
          paymentMethodIds: methodIds,
        ),
      ),
    );
  }, reasons: _reasons);

  static CashRules _rules(dto.CashRules rules) => CashRules(
    discountLimitPercent: rules.discountLimitPercent.toDouble(),
    lateDeposit: switch (rules.lateCancellationPolicy) {
      dto.LateCancellationPolicy.RETAIN => LateDepositPolicy.retain,
      dto.LateCancellationPolicy.CREDIT => LateDepositPolicy.credit,
    },
    creditExpiryMonths: rules.creditExpiryMonths,
  );
}
