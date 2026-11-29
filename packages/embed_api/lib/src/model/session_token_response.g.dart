// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_token_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionTokenResponse _$SessionTokenResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SessionTokenResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['accessToken', 'tokenType', 'expiresIn', 'employee'],
  );
  final val = SessionTokenResponse(
    accessToken: $checkedConvert('accessToken', (v) => v as String),
    tokenType: $checkedConvert('tokenType', (v) => v as String),
    expiresIn: $checkedConvert('expiresIn', (v) => (v as num).toInt()),
    employee: $checkedConvert(
      'employee',
      (v) => SessionEmployeeResponse.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$SessionTokenResponseToJson(
  SessionTokenResponse instance,
) => <String, dynamic>{
  'accessToken': instance.accessToken,
  'tokenType': instance.tokenType,
  'expiresIn': instance.expiresIn,
  'employee': instance.employee.toJson(),
};
