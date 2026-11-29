//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'refund_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RefundRequest {
  /// Returns a new [RefundRequest] instance.
  RefundRequest({

     this.toCredit = false,

     this.paymentMethodId,

     this.operationNumber,
  });

      /// Queda como saldo a favor de la clienta, en vez de devolverse en dinero
  @JsonKey(
    defaultValue: false,
    name: r'toCredit',
    required: false,
    includeIfNull: false,
  )


  final bool? toCredit;



      /// Metodo con el que se devuelve. Si es efectivo, cuenta como salida de caja.
  @JsonKey(
    
    name: r'paymentMethodId',
    required: false,
    includeIfNull: false,
  )


  final String? paymentMethodId;



  @JsonKey(
    
    name: r'operationNumber',
    required: false,
    includeIfNull: false,
  )


  final String? operationNumber;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RefundRequest &&
      other.toCredit == toCredit &&
      other.paymentMethodId == paymentMethodId &&
      other.operationNumber == operationNumber;

    @override
    int get hashCode =>
        toCredit.hashCode +
        paymentMethodId.hashCode +
        operationNumber.hashCode;

  factory RefundRequest.fromJson(Map<String, dynamic> json) => _$RefundRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RefundRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

