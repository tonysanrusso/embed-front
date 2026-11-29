import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/center_rules.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/center_rules_gateway.dart';
import 'settings_guard.dart';

/// Las reglas del centro sobre sus citas, contra la API de la app.
class CenterRulesApiGateway implements CenterRulesGateway {
  const CenterRulesApiGateway(this._client);

  final ApiClient _client;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-CTR-4222': SettingsFailureReason.invalid,
    'ERR-CTR-4227': SettingsFailureReason.invalid,
  };

  /// La hora de un `HH:mm`, en minutos desde la medianoche.
  static int _minute(String? time) {
    final parts = (time ?? '10:00').split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String _time(int minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:'
      '${(minute % 60).toString().padLeft(2, '0')}';

  static BookingRules _rules(dto.BookingRules rules) => BookingRules(
    slotMinutes: rules.slotMinutes,
    lateCancellationHours: rules.lateCancellationHours,
    depositHoldHours: rules.depositHoldHours,
    noShowEnabled: rules.noShowRuleEnabled,
    noShow: NoShowRule(
      count: rules.noShowRuleCount,
      months: rules.noShowRuleMonths,
      kind: switch (rules.noShowDepositType) {
        dto.NoShowDepositType.FIXED => NoShowDepositKind.fixed,
        dto.NoShowDepositType.PERCENT => NoShowDepositKind.percent,
        null => null,
      },
      value: rules.noShowDepositValue?.toDouble(),
    ),
    // Sin decirlo, el centro recuerda sus citas.
    remindersEnabled: rules.remindersEnabled ?? true,
    reminderMinute: _minute(rules.reminderSendTime),
  );

  @override
  Future<BookingRules> bookingRules() => guardSettings(() async {
    return _rules(
      await _client.send((api) => api.getAppCenterApi().getBookingRules()),
    );
  });

  @override
  Future<BookingRules> saveBookingRules(BookingRules rules) =>
      guardSettings(() async {
        final noShow = rules.noShow;
        final saved = await _client.send(
          (api) => api.getAppCenterApi().updateBookingRules(
            bookingRules: dto.BookingRules(
              slotMinutes: rules.slotMinutes,
              lateCancellationHours: rules.lateCancellationHours!,
              depositHoldHours: rules.depositHoldHours!,
              noShowRuleEnabled: rules.noShowEnabled,
              noShowRuleCount: noShow.count,
              noShowRuleMonths: noShow.months,
              noShowDepositType: switch (noShow.kind) {
                NoShowDepositKind.fixed => dto.NoShowDepositType.FIXED,
                NoShowDepositKind.percent => dto.NoShowDepositType.PERCENT,
                null => null,
              },
              noShowDepositValue: noShow.value,
              remindersEnabled: rules.remindersEnabled,
              reminderSendTime: _time(rules.reminderMinute),
            ),
          ),
        );
        return _rules(saved);
      }, reasons: _reasons);

  @override
  Future<int> questionnaireMonths() => guardSettings(() async {
    final rules = await _client.send(
      (api) => api.getAppCenterApi().getClinicalRules(),
    );
    return rules.questionnaireValidityMonths;
  });

  @override
  Future<int> saveQuestionnaireMonths(int months) => guardSettings(() async {
    final saved = await _client.send(
      (api) => api.getAppCenterApi().updateClinicalRules(
        clinicalRules: dto.ClinicalRules(questionnaireValidityMonths: months),
      ),
    );
    return saved.questionnaireValidityMonths;
  }, reasons: _reasons);
}
