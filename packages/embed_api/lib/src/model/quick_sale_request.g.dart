// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_sale_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuickSaleRequest _$QuickSaleRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuickSaleRequest', json, ($checkedConvert) {
      final val = QuickSaleRequest(
        clientId: $checkedConvert('clientId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$QuickSaleRequestToJson(QuickSaleRequest instance) =>
    <String, dynamic>{'clientId': ?instance.clientId};
