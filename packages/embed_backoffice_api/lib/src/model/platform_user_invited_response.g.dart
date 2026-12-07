// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_user_invited_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformUserInvitedResponse _$PlatformUserInvitedResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PlatformUserInvitedResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['user', 'invitationSent']);
  final val = PlatformUserInvitedResponse(
    user: $checkedConvert(
      'user',
      (v) => PlatformUserResponse.fromJson(v as Map<String, dynamic>),
    ),
    invitationSent: $checkedConvert('invitationSent', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$PlatformUserInvitedResponseToJson(
  PlatformUserInvitedResponse instance,
) => <String, dynamic>{
  'user': instance.user.toJson(),
  'invitationSent': instance.invitationSent,
};
