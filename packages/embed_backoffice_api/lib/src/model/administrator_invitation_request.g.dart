// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'administrator_invitation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdministratorInvitationRequest _$AdministratorInvitationRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdministratorInvitationRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['email']);
  final val = AdministratorInvitationRequest(
    email: $checkedConvert('email', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdministratorInvitationRequestToJson(
  AdministratorInvitationRequest instance,
) => <String, dynamic>{'email': instance.email};
