// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_deletion_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterDeletionRequest _$CenterDeletionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CenterDeletionRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['tradeName']);
  final val = CenterDeletionRequest(
    tradeName: $checkedConvert('tradeName', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CenterDeletionRequestToJson(
  CenterDeletionRequest instance,
) => <String, dynamic>{'tradeName': instance.tradeName};
