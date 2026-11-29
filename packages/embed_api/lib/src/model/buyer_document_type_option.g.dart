// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'buyer_document_type_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BuyerDocumentTypeOption _$BuyerDocumentTypeOptionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BuyerDocumentTypeOption', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['code', 'name', 'company', 'digitsOnly'],
  );
  final val = BuyerDocumentTypeOption(
    code: $checkedConvert('code', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    company: $checkedConvert('company', (v) => v as bool),
    digitsOnly: $checkedConvert('digitsOnly', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BuyerDocumentTypeOptionToJson(
  BuyerDocumentTypeOption instance,
) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
  'company': instance.company,
  'digitsOnly': instance.digitsOnly,
};
