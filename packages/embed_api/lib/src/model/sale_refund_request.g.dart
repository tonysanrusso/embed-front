// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_refund_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleRefundRequest _$SaleRefundRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleRefundRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['lineIds', 'reason']);
      final val = SaleRefundRequest(
        lineIds: $checkedConvert(
          'lineIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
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

Map<String, dynamic> _$SaleRefundRequestToJson(SaleRefundRequest instance) =>
    <String, dynamic>{
      'lineIds': instance.lineIds,
      'reason': instance.reason,
      'refund': ?instance.refund?.toJson(),
    };
