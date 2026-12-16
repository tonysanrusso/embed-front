// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_deletion_account.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterDeletionAccount _$CenterDeletionAccountFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CenterDeletionAccount', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['email', 'fullName', 'kept']);
  final val = CenterDeletionAccount(
    email: $checkedConvert('email', (v) => v as String),
    fullName: $checkedConvert('fullName', (v) => v as String),
    kept: $checkedConvert('kept', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$CenterDeletionAccountToJson(
  CenterDeletionAccount instance,
) => <String, dynamic>{
  'email': instance.email,
  'fullName': instance.fullName,
  'kept': instance.kept,
};
