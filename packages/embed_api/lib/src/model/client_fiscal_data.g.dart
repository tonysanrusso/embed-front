// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_fiscal_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientFiscalData _$ClientFiscalDataFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientFiscalData', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['taxId', 'legalName']);
      final val = ClientFiscalData(
        documentType: $checkedConvert('documentType', (v) => v as String?),
        taxId: $checkedConvert('taxId', (v) => v as String),
        legalName: $checkedConvert('legalName', (v) => v as String),
        address: $checkedConvert('address', (v) => v as String?),
        isDefault: $checkedConvert('isDefault', (v) => v as bool? ?? false),
      );
      return val;
    });

Map<String, dynamic> _$ClientFiscalDataToJson(ClientFiscalData instance) =>
    <String, dynamic>{
      'documentType': ?instance.documentType,
      'taxId': instance.taxId,
      'legalName': instance.legalName,
      'address': ?instance.address,
      'isDefault': ?instance.isDefault,
    };
