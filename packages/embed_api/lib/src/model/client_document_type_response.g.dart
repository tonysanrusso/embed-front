// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_document_type_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientDocumentTypeResponse _$ClientDocumentTypeResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientDocumentTypeResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['code', 'name', 'digitsOnly']);
  final val = ClientDocumentTypeResponse(
    code: $checkedConvert('code', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    digitsOnly: $checkedConvert('digitsOnly', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ClientDocumentTypeResponseToJson(
  ClientDocumentTypeResponse instance,
) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
  'digitsOnly': instance.digitsOnly,
};
