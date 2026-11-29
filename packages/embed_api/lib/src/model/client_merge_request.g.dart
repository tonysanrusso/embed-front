// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_merge_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientMergeRequest _$ClientMergeRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientMergeRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['duplicateClientId']);
      final val = ClientMergeRequest(
        duplicateClientId: $checkedConvert(
          'duplicateClientId',
          (v) => v as String,
        ),
      );
      return val;
    });

Map<String, dynamic> _$ClientMergeRequestToJson(ClientMergeRequest instance) =>
    <String, dynamic>{'duplicateClientId': instance.duplicateClientId};
