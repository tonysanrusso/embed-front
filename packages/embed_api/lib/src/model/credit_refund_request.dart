//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'credit_refund_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreditRefundRequest {
  /// Returns a new [CreditRefundRequest] instance.
  CreditRefundRequest({

    required  this.amount,

    required  this.paymentMethodId,

     this.note,
  });

          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final num amount;



  @JsonKey(
    
    name: r'paymentMethodId',
    required: true,
    includeIfNull: false,
  )


  final String paymentMethodId;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: false,
  )


  final String? note;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreditRefundRequest &&
      other.amount == amount &&
      other.paymentMethodId == paymentMethodId &&
      other.note == note;

    @override
    int get hashCode =>
        amount.hashCode +
        paymentMethodId.hashCode +
        note.hashCode;

  factory CreditRefundRequest.fromJson(Map<String, dynamic> json) => _$CreditRefundRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreditRefundRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

