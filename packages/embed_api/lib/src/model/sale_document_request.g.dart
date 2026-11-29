// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_document_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleDocumentRequest _$SaleDocumentRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleDocumentRequest', json, ($checkedConvert) {
      final val = SaleDocumentRequest(
        typeCode: $checkedConvert('typeCode', (v) => v as String?),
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
      );
      return val;
    });

Map<String, dynamic> _$SaleDocumentRequestToJson(
  SaleDocumentRequest instance,
) => <String, dynamic>{
  'typeCode': ?instance.typeCode,
  'buyerDocumentType': ?instance.buyerDocumentType,
  'buyerDocumentNumber': ?instance.buyerDocumentNumber,
  'buyerName': ?instance.buyerName,
  'buyerAddress': ?instance.buyerAddress,
};
