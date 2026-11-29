// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fiscal_document_number_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FiscalDocumentNumberRequest _$FiscalDocumentNumberRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('FiscalDocumentNumberRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['series', 'number']);
  final val = FiscalDocumentNumberRequest(
    series: $checkedConvert('series', (v) => v as String),
    number: $checkedConvert('number', (v) => v as String),
    issuedAt: $checkedConvert(
      'issuedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$FiscalDocumentNumberRequestToJson(
  FiscalDocumentNumberRequest instance,
) => <String, dynamic>{
  'series': instance.series,
  'number': instance.number,
  'issuedAt': ?instance.issuedAt?.toIso8601String(),
};
