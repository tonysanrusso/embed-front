//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'payment_method_fee_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentMethodFeeRequest {
  /// Returns a new [PaymentMethodFeeRequest] instance.
  PaymentMethodFeeRequest({

    required  this.feePercent,

     this.feeFixed,
  });

      /// Tanto por ciento de lo cobrado, con dos decimales como mucho. 0 - sin comision.
          // minimum: 0
          // maximum: 30
  @JsonKey(
    
    name: r'feePercent',
    required: true,
    includeIfNull: false,
  )


  final num feePercent;



      /// Parte fija por cada cobro, con dos decimales como mucho. Si falta, no la hay.
          // minimum: 0
  @JsonKey(
    
    name: r'feeFixed',
    required: false,
    includeIfNull: false,
  )


  final num? feeFixed;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PaymentMethodFeeRequest &&
      other.feePercent == feePercent &&
      other.feeFixed == feeFixed;

    @override
    int get hashCode =>
        feePercent.hashCode +
        feeFixed.hashCode;

  factory PaymentMethodFeeRequest.fromJson(Map<String, dynamic> json) => _$PaymentMethodFeeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentMethodFeeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

