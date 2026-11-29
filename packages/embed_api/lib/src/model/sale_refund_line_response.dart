//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'sale_refund_line_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleRefundLineResponse {
  /// Returns a new [SaleRefundLineResponse] instance.
  SaleRefundLineResponse({

    required  this.saleLineId,

    required  this.amount,
  });

  @JsonKey(
    
    name: r'saleLineId',
    required: true,
    includeIfNull: false,
  )


  final String saleLineId;



      /// Lo que la clienta pago por la linea, con impuesto incluido
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final num amount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleRefundLineResponse &&
      other.saleLineId == saleLineId &&
      other.amount == amount;

    @override
    int get hashCode =>
        saleLineId.hashCode +
        amount.hashCode;

  factory SaleRefundLineResponse.fromJson(Map<String, dynamic> json) => _$SaleRefundLineResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SaleRefundLineResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

