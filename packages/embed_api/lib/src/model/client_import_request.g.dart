// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_import_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientImportRequest _$ClientImportRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientImportRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['fileName', 'content']);
      final val = ClientImportRequest(
        fileName: $checkedConvert('fileName', (v) => v as String),
        content: $checkedConvert('content', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ClientImportRequestToJson(
  ClientImportRequest instance,
) => <String, dynamic>{
  'fileName': instance.fileName,
  'content': instance.content,
};
