// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_client_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleClientRequest _$SaleClientRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleClientRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['clientId']);
      final val = SaleClientRequest(
        clientId: $checkedConvert('clientId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SaleClientRequestToJson(SaleClientRequest instance) =>
    <String, dynamic>{'clientId': instance.clientId};
