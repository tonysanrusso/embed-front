// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'awaiting_consent_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AwaitingConsentResponse _$AwaitingConsentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AwaitingConsentResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['lineIds']);
  final val = AwaitingConsentResponse(
    lineIds: $checkedConvert(
      'lineIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AwaitingConsentResponseToJson(
  AwaitingConsentResponse instance,
) => <String, dynamic>{'lineIds': instance.lineIds.toList()};
