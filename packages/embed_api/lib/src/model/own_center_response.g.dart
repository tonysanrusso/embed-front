// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'own_center_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OwnCenterResponse _$OwnCenterResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OwnCenterResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'tradeName',
          'countryCode',
          'locale',
          'currency',
          'status',
          'enabledModules',
          'sessionLockMinutes',
          'lockOnScreenOff',
          'phonePrefix',
          'clientTerm',
        ],
      );
      final val = OwnCenterResponse(
        id: $checkedConvert('id', (v) => v as String),
        tradeName: $checkedConvert('tradeName', (v) => v as String),
        countryCode: $checkedConvert('countryCode', (v) => v as String),
        locale: $checkedConvert('locale', (v) => v as String),
        currency: $checkedConvert('currency', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$OwnCenterStatusEnumMap, v),
        ),
        trialEndsOn: $checkedConvert('trialEndsOn', (v) => v as String?),
        enabledModules: $checkedConvert(
          'enabledModules',
          (v) => (v as List<dynamic>)
              .map((e) => $enumDecode(_$OwnCenterModuleEnumMap, e))
              .toList(),
        ),
        sessionLockMinutes: $checkedConvert(
          'sessionLockMinutes',
          (v) => (v as num).toInt(),
        ),
        lockOnScreenOff: $checkedConvert('lockOnScreenOff', (v) => v as bool),
        phonePrefix: $checkedConvert('phonePrefix', (v) => v as String),
        clientTerm: $checkedConvert(
          'clientTerm',
          (v) => ClientTermOption.fromJson(v as Map<String, dynamic>),
        ),
        ticketPrinter: $checkedConvert(
          'ticketPrinter',
          (v) => v == null
              ? null
              : TicketPrinterSetup.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OwnCenterResponseToJson(OwnCenterResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tradeName': instance.tradeName,
      'countryCode': instance.countryCode,
      'locale': instance.locale,
      'currency': instance.currency,
      'status': _$OwnCenterStatusEnumMap[instance.status]!,
      'trialEndsOn': ?instance.trialEndsOn,
      'enabledModules': instance.enabledModules
          .map((e) => _$OwnCenterModuleEnumMap[e]!)
          .toList(),
      'sessionLockMinutes': instance.sessionLockMinutes,
      'lockOnScreenOff': instance.lockOnScreenOff,
      'phonePrefix': instance.phonePrefix,
      'clientTerm': instance.clientTerm.toJson(),
      'ticketPrinter': ?instance.ticketPrinter?.toJson(),
    };

const _$OwnCenterStatusEnumMap = {
  OwnCenterStatus.TRIAL: 'TRIAL',
  OwnCenterStatus.ACTIVE: 'ACTIVE',
  OwnCenterStatus.SUSPENDED: 'SUSPENDED',
  OwnCenterStatus.BLOCKED: 'BLOCKED',
};

const _$OwnCenterModuleEnumMap = {
  OwnCenterModule.CLINICAL_RECORD: 'CLINICAL_RECORD',
  OwnCenterModule.CLINICAL_PHOTOS: 'CLINICAL_PHOTOS',
  OwnCenterModule.MANAGED_BILLING: 'MANAGED_BILLING',
};
