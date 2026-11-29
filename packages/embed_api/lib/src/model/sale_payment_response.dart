//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/payment_direction.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_payment_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SalePaymentResponse {
  /// Returns a new [SalePaymentResponse] instance.
  SalePaymentResponse({

    required  this.id,

    required  this.direction,

    required  this.paymentMethodId,

    required  this.paymentMethodCode,

    required  this.paymentMethodName,

    required  this.amount,

     this.operationNumber,

     this.cashReceived,

     this.changeGiven,

    required  this.paidAt,

    required  this.receivedBy,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'direction',
    required: true,
    includeIfNull: false,
  )


  final PaymentDirection direction;



  @JsonKey(
    
    name: r'paymentMethodId',
    required: true,
    includeIfNull: false,
  )


  final String paymentMethodId;



  @JsonKey(
    
    name: r'paymentMethodCode',
    required: true,
    includeIfNull: false,
  )


  final String paymentMethodCode;



  @JsonKey(
    
    name: r'paymentMethodName',
    required: true,
    includeIfNull: false,
  )


  final String paymentMethodName;



  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final num amount;



  @JsonKey(
    
    name: r'operationNumber',
    required: false,
    includeIfNull: false,
  )


  final String? operationNumber;



  @JsonKey(
    
    name: r'cashReceived',
    required: false,
    includeIfNull: false,
  )


  final num? cashReceived;



      /// El vuelto
  @JsonKey(
    
    name: r'changeGiven',
    required: false,
    includeIfNull: false,
  )


  final num? changeGiven;



  @JsonKey(
    
    name: r'paidAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime paidAt;



  @JsonKey(
    
    name: r'receivedBy',
    required: true,
    includeIfNull: false,
  )


  final String receivedBy;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SalePaymentResponse &&
      other.id == id &&
      other.direction == direction &&
      other.paymentMethodId == paymentMethodId &&
      other.paymentMethodCode == paymentMethodCode &&
      other.paymentMethodName == paymentMethodName &&
      other.amount == amount &&
      other.operationNumber == operationNumber &&
      other.cashReceived == cashReceived &&
      other.changeGiven == changeGiven &&
      other.paidAt == paidAt &&
      other.receivedBy == receivedBy;

    @override
    int get hashCode =>
        id.hashCode +
        direction.hashCode +
        paymentMethodId.hashCode +
        paymentMethodCode.hashCode +
        paymentMethodName.hashCode +
        amount.hashCode +
        operationNumber.hashCode +
        cashReceived.hashCode +
        changeGiven.hashCode +
        paidAt.hashCode +
        receivedBy.hashCode;

  factory SalePaymentResponse.fromJson(Map<String, dynamic> json) => _$SalePaymentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SalePaymentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

