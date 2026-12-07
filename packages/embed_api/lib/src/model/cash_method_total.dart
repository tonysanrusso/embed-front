//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/payment_method_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cash_method_total.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashMethodTotal {
  /// Returns a new [CashMethodTotal] instance.
  CashMethodTotal({

    required  this.paymentMethodId,

    required  this.code,

    required  this.name,

    required  this.kind,

    required  this.charged,

    required  this.refunded,

    required  this.net,

    required  this.fee,
  });

  @JsonKey(
    
    name: r'paymentMethodId',
    required: true,
    includeIfNull: false,
  )


  final String paymentMethodId;



  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final PaymentMethodKind kind;



  @JsonKey(
    
    name: r'charged',
    required: true,
    includeIfNull: false,
  )


  final num charged;



  @JsonKey(
    
    name: r'refunded',
    required: true,
    includeIfNull: false,
  )


  final num refunded;



  @JsonKey(
    
    name: r'net',
    required: true,
    includeIfNull: false,
  )


  final num net;



      /// Comision estimada que el proveedor del metodo se queda de lo cobrado con el en la sesion: la de cada cobro, calculada al hacerlo con la que el centro tenia puesta, menos la de lo devuelto por el mismo metodo. Lo que llega al centro es `net - fee`. Puede ser negativa si en la sesion solo se devolvio. 
  @JsonKey(
    
    name: r'fee',
    required: true,
    includeIfNull: false,
  )


  final num fee;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashMethodTotal &&
      other.paymentMethodId == paymentMethodId &&
      other.code == code &&
      other.name == name &&
      other.kind == kind &&
      other.charged == charged &&
      other.refunded == refunded &&
      other.net == net &&
      other.fee == fee;

    @override
    int get hashCode =>
        paymentMethodId.hashCode +
        code.hashCode +
        name.hashCode +
        kind.hashCode +
        charged.hashCode +
        refunded.hashCode +
        net.hashCode +
        fee.hashCode;

  factory CashMethodTotal.fromJson(Map<String, dynamic> json) => _$CashMethodTotalFromJson(json);

  Map<String, dynamic> toJson() => _$CashMethodTotalToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

