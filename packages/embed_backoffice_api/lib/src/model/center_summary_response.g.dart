// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterSummaryResponse _$CenterSummaryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CenterSummaryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'tradeName',
      'countryCode',
      'status',
      'ownerEmail',
      'createdAt',
    ],
  );
  final val = CenterSummaryResponse(
    id: $checkedConvert('id', (v) => v as String),
    tradeName: $checkedConvert('tradeName', (v) => v as String),
    countryCode: $checkedConvert('countryCode', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CenterStatusEnumMap, v),
    ),
    trialEndsOn: $checkedConvert('trialEndsOn', (v) => v as String?),
    paidUntil: $checkedConvert('paidUntil', (v) => v as String?),
    ownerName: $checkedConvert('ownerName', (v) => v as String?),
    ownerEmail: $checkedConvert('ownerEmail', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CenterSummaryResponseToJson(
  CenterSummaryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'tradeName': instance.tradeName,
  'countryCode': instance.countryCode,
  'status': _$CenterStatusEnumMap[instance.status]!,
  'trialEndsOn': ?instance.trialEndsOn,
  'paidUntil': ?instance.paidUntil,
  'ownerName': ?instance.ownerName,
  'ownerEmail': instance.ownerEmail,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$CenterStatusEnumMap = {
  CenterStatus.TRIAL: 'TRIAL',
  CenterStatus.ACTIVE: 'ACTIVE',
  CenterStatus.SUSPENDED: 'SUSPENDED',
  CenterStatus.BLOCKED: 'BLOCKED',
};
