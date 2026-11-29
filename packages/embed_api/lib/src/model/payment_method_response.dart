//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/payment_method_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'payment_method_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentMethodResponse {
  /// Returns a new [PaymentMethodResponse] instance.
  PaymentMethodResponse({

    required  this.id,

    required  this.code,

    required  this.name,

    required  this.kind,

    required  this.allowsOperationNumber,

    required  this.enabled,

    required  this.sortOrder,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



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



      /// Admite anotar el numero de operacion, para cuadrar la caja
  @JsonKey(
    
    name: r'allowsOperationNumber',
    required: true,
    includeIfNull: false,
  )


  final bool allowsOperationNumber;



  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;



  @JsonKey(
    
    name: r'sortOrder',
    required: true,
    includeIfNull: false,
  )


  final int sortOrder;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PaymentMethodResponse &&
      other.id == id &&
      other.code == code &&
      other.name == name &&
      other.kind == kind &&
      other.allowsOperationNumber == allowsOperationNumber &&
      other.enabled == enabled &&
      other.sortOrder == sortOrder;

    @override
    int get hashCode =>
        id.hashCode +
        code.hashCode +
        name.hashCode +
        kind.hashCode +
        allowsOperationNumber.hashCode +
        enabled.hashCode +
        sortOrder.hashCode;

  factory PaymentMethodResponse.fromJson(Map<String, dynamic> json) => _$PaymentMethodResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentMethodResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

