// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'administrator_login_email_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdministratorLoginEmailRequest _$AdministratorLoginEmailRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdministratorLoginEmailRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['email']);
  final val = AdministratorLoginEmailRequest(
    email: $checkedConvert('email', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdministratorLoginEmailRequestToJson(
  AdministratorLoginEmailRequest instance,
) => <String, dynamic>{'email': instance.email};
