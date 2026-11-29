//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'sale_payment_item.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SalePaymentItem {
  /// Returns a new [SalePaymentItem] instance.
  SalePaymentItem({

    required  this.paymentMethodId,

    required  this.amount,

     this.operationNumber,

     this.cashReceived,
  });

  @JsonKey(
    
    name: r'paymentMethodId',
    required: true,
    includeIfNull: false,
  )


  final String paymentMethodId;



      /// Lo que se cobra con este metodo
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final num amount;



      /// Numero de operacion de Yape, Plin, transferencia o tarjeta. Opcional.
  @JsonKey(
    
    name: r'operationNumber',
    required: false,
    includeIfNull: false,
  )


  final String? operationNumber;



      /// En efectivo, lo que entrega la clienta. Con el se calcula el vuelto.
          // minimum: 0
  @JsonKey(
    
    name: r'cashReceived',
    required: false,
    includeIfNull: false,
  )


  final num? cashReceived;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SalePaymentItem &&
      other.paymentMethodId == paymentMethodId &&
      other.amount == amount &&
      other.operationNumber == operationNumber &&
      other.cashReceived == cashReceived;

    @override
    int get hashCode =>
        paymentMethodId.hashCode +
        amount.hashCode +
        operationNumber.hashCode +
        cashReceived.hashCode;

  factory SalePaymentItem.fromJson(Map<String, dynamic> json) => _$SalePaymentItemFromJson(json);

  Map<String, dynamic> toJson() => _$SalePaymentItemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

