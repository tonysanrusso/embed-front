// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_void_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleVoidRequest _$SaleVoidRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleVoidRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reason']);
      final val = SaleVoidRequest(
        reason: $checkedConvert('reason', (v) => v as String),
        refund: $checkedConvert(
          'refund',
          (v) => v == null
              ? null
              : RefundRequest.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SaleVoidRequestToJson(SaleVoidRequest instance) =>
    <String, dynamic>{
      'reason': instance.reason,
      'refund': ?instance.refund?.toJson(),
    };
