// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fiscal_document_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FiscalDocumentResponse _$FiscalDocumentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('FiscalDocumentResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'saleId',
      'typeCode',
      'typeName',
      'kind',
      'status',
      'currency',
      'total',
    ],
  );
  final val = FiscalDocumentResponse(
    id: $checkedConvert('id', (v) => v as String),
    saleId: $checkedConvert('saleId', (v) => v as String),
    typeCode: $checkedConvert('typeCode', (v) => v as String),
    typeName: $checkedConvert('typeName', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$FiscalDocumentKindEnumMap, v),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$FiscalDocumentStatusEnumMap, v),
    ),
    series: $checkedConvert('series', (v) => v as String?),
    number: $checkedConvert('number', (v) => v as String?),
    buyerDocumentType: $checkedConvert(
      'buyerDocumentType',
      (v) => v as String?,
    ),
    buyerDocumentNumber: $checkedConvert(
      'buyerDocumentNumber',
      (v) => v as String?,
    ),
    buyerName: $checkedConvert('buyerName', (v) => v as String?),
    buyerAddress: $checkedConvert('buyerAddress', (v) => v as String?),
    currency: $checkedConvert('currency', (v) => v as String),
    total: $checkedConvert('total', (v) => v as num),
    creditedDocumentId: $checkedConvert(
      'creditedDocumentId',
      (v) => v as String?,
    ),
    createdAt: $checkedConvert(
      'createdAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    issuedAt: $checkedConvert(
      'issuedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$FiscalDocumentResponseToJson(
  FiscalDocumentResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'saleId': instance.saleId,
  'typeCode': instance.typeCode,
  'typeName': instance.typeName,
  'kind': _$FiscalDocumentKindEnumMap[instance.kind]!,
  'status': _$FiscalDocumentStatusEnumMap[instance.status]!,
  'series': ?instance.series,
  'number': ?instance.number,
  'buyerDocumentType': ?instance.buyerDocumentType,
  'buyerDocumentNumber': ?instance.buyerDocumentNumber,
  'buyerName': ?instance.buyerName,
  'buyerAddress': ?instance.buyerAddress,
  'currency': instance.currency,
  'total': instance.total,
  'creditedDocumentId': ?instance.creditedDocumentId,
  'createdAt': ?instance.createdAt?.toIso8601String(),
  'issuedAt': ?instance.issuedAt?.toIso8601String(),
};

const _$FiscalDocumentKindEnumMap = {
  FiscalDocumentKind.RECEIPT: 'RECEIPT',
  FiscalDocumentKind.INVOICE: 'INVOICE',
  FiscalDocumentKind.CREDIT_NOTE: 'CREDIT_NOTE',
};

const _$FiscalDocumentStatusEnumMap = {
  FiscalDocumentStatus.PENDING_NUMBER: 'PENDING_NUMBER',
  FiscalDocumentStatus.QUEUED: 'QUEUED',
  FiscalDocumentStatus.ACCEPTED: 'ACCEPTED',
  FiscalDocumentStatus.REJECTED: 'REJECTED',
};
