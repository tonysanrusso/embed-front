// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_payment_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalePaymentRequest _$SalePaymentRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SalePaymentRequest', json, ($checkedConvert) {
      final val = SalePaymentRequest(
        payments: $checkedConvert(
          'payments',
          (v) => (v as List<dynamic>?)
              ?.map((e) => SalePaymentItem.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        document: $checkedConvert(
          'document',
          (v) => v == null
              ? null
              : SaleDocumentRequest.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SalePaymentRequestToJson(SalePaymentRequest instance) =>
    <String, dynamic>{
      'payments': ?instance.payments?.map((e) => e.toJson()).toList(),
      'document': ?instance.document?.toJson(),
    };
