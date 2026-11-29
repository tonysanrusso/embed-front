// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterResponse _$CenterResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'tradeName',
          'countryCode',
          'locale',
          'currency',
          'status',
          'billingMode',
          'ownerEmail',
          'modules',
          'createdAt',
        ],
      );
      final val = CenterResponse(
        id: $checkedConvert('id', (v) => v as String),
        tradeName: $checkedConvert('tradeName', (v) => v as String),
        legalName: $checkedConvert('legalName', (v) => v as String?),
        taxId: $checkedConvert('taxId', (v) => v as String?),
        centerTypes: $checkedConvert(
          'centerTypes',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        countryCode: $checkedConvert('countryCode', (v) => v as String),
        locale: $checkedConvert('locale', (v) => v as String),
        currency: $checkedConvert('currency', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$CenterStatusEnumMap, v),
        ),
        trialEndsOn: $checkedConvert('trialEndsOn', (v) => v as String?),
        paidUntil: $checkedConvert('paidUntil', (v) => v as String?),
        billingMode: $checkedConvert(
          'billingMode',
          (v) => $enumDecode(_$BillingModeEnumMap, v),
        ),
        ownerName: $checkedConvert('ownerName', (v) => v as String?),
        ownerEmail: $checkedConvert('ownerEmail', (v) => v as String),
        ownerPhone: $checkedConvert('ownerPhone', (v) => v as String?),
        internalNotes: $checkedConvert('internalNotes', (v) => v as String?),
        modules: $checkedConvert(
          'modules',
          (v) => (v as List<dynamic>)
              .map((e) => CenterModule.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CenterResponseToJson(CenterResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tradeName': instance.tradeName,
      'legalName': ?instance.legalName,
      'taxId': ?instance.taxId,
      'centerTypes': ?instance.centerTypes,
      'countryCode': instance.countryCode,
      'locale': instance.locale,
      'currency': instance.currency,
      'status': _$CenterStatusEnumMap[instance.status]!,
      'trialEndsOn': ?instance.trialEndsOn,
      'paidUntil': ?instance.paidUntil,
      'billingMode': _$BillingModeEnumMap[instance.billingMode]!,
      'ownerName': ?instance.ownerName,
      'ownerEmail': instance.ownerEmail,
      'ownerPhone': ?instance.ownerPhone,
      'internalNotes': ?instance.internalNotes,
      'modules': instance.modules.map((e) => e.toJson()).toList(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$CenterStatusEnumMap = {
  CenterStatus.TRIAL: 'TRIAL',
  CenterStatus.ACTIVE: 'ACTIVE',
  CenterStatus.SUSPENDED: 'SUSPENDED',
  CenterStatus.BLOCKED: 'BLOCKED',
};

const _$BillingModeEnumMap = {
  BillingMode.EXTERNAL: 'EXTERNAL',
  BillingMode.MANAGED: 'MANAGED',
  BillingMode.OWN_PROVIDER: 'OWN_PROVIDER',
};
