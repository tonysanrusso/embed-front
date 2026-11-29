// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_document_options_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleDocumentOptionsResponse _$SaleDocumentOptionsResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SaleDocumentOptionsResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['documentTypes', 'buyerDocumentTypes']);
  final val = SaleDocumentOptionsResponse(
    documentTypes: $checkedConvert(
      'documentTypes',
      (v) => (v as List<dynamic>)
          .map(
            (e) => SaleDocumentTypeOption.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    buyerDocumentTypes: $checkedConvert(
      'buyerDocumentTypes',
      (v) => (v as List<dynamic>)
          .map(
            (e) => BuyerDocumentTypeOption.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SaleDocumentOptionsResponseToJson(
  SaleDocumentOptionsResponse instance,
) => <String, dynamic>{
  'documentTypes': instance.documentTypes.map((e) => e.toJson()).toList(),
  'buyerDocumentTypes': instance.buyerDocumentTypes
      .map((e) => e.toJson())
      .toList(),
};
