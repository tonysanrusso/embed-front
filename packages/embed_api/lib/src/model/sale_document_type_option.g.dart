// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_document_type_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleDocumentTypeOption _$SaleDocumentTypeOptionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SaleDocumentTypeOption', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'code',
      'name',
      'kind',
      'requiresBuyerTaxId',
      'preferred',
    ],
  );
  final val = SaleDocumentTypeOption(
    code: $checkedConvert('code', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$FiscalDocumentKindEnumMap, v),
    ),
    requiresBuyerTaxId: $checkedConvert('requiresBuyerTaxId', (v) => v as bool),
    buyerIdRequiredAbove: $checkedConvert(
      'buyerIdRequiredAbove',
      (v) => v as num?,
    ),
    preferred: $checkedConvert('preferred', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$SaleDocumentTypeOptionToJson(
  SaleDocumentTypeOption instance,
) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
  'kind': _$FiscalDocumentKindEnumMap[instance.kind]!,
  'requiresBuyerTaxId': instance.requiresBuyerTaxId,
  'buyerIdRequiredAbove': ?instance.buyerIdRequiredAbove,
  'preferred': instance.preferred,
};

const _$FiscalDocumentKindEnumMap = {
  FiscalDocumentKind.RECEIPT: 'RECEIPT',
  FiscalDocumentKind.INVOICE: 'INVOICE',
  FiscalDocumentKind.CREDIT_NOTE: 'CREDIT_NOTE',
};
