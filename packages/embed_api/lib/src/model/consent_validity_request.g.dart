// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_validity_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConsentValidityRequest _$ConsentValidityRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConsentValidityRequest', json, ($checkedConvert) {
  final val = ConsentValidityRequest(
    months: $checkedConvert('months', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$ConsentValidityRequestToJson(
  ConsentValidityRequest instance,
) => <String, dynamic>{'months': ?instance.months};
