//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'payment_method_order_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentMethodOrderRequest {
  /// Returns a new [PaymentMethodOrderRequest] instance.
  PaymentMethodOrderRequest({

    required  this.paymentMethodIds,
  });

      /// Todos los del centro, una vez cada uno, del primero al ultimo
  @JsonKey(
    
    name: r'paymentMethodIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> paymentMethodIds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PaymentMethodOrderRequest &&
      other.paymentMethodIds == paymentMethodIds;

    @override
    int get hashCode =>
        paymentMethodIds.hashCode;

  factory PaymentMethodOrderRequest.fromJson(Map<String, dynamic> json) => _$PaymentMethodOrderRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentMethodOrderRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

