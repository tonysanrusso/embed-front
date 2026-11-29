//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/sale_product_line.dart';
import 'package:embed_api/src/model/discount.dart';
import 'package:embed_api/src/model/sale_service_discount.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleUpdateRequest {
  /// Returns a new [SaleUpdateRequest] instance.
  SaleUpdateRequest({

     this.products,

     this.serviceDiscounts,

     this.discount,

     this.creditToApply,

     this.notes,

     this.approvalPin,
  });

      /// Los productos, uno por producto, con su cantidad
  @JsonKey(
    
    name: r'products',
    required: false,
    includeIfNull: false,
  )


  final List<SaleProductLine>? products;



      /// Descuento de cada servicio de la cita
  @JsonKey(
    
    name: r'serviceDiscounts',
    required: false,
    includeIfNull: false,
  )


  final List<SaleServiceDiscount>? serviceDiscounts;



  @JsonKey(
    
    name: r'discount',
    required: false,
    includeIfNull: false,
  )


  final Discount? discount;



      /// Saldo a favor que la clienta usa, entero o en parte
          // minimum: 0
  @JsonKey(
    
    name: r'creditToApply',
    required: false,
    includeIfNull: false,
  )


  final num? creditToApply;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



      /// PIN de un administrador, para aprobar en la misma pantalla un descuento por encima del limite del centro. 
  @JsonKey(
    
    name: r'approvalPin',
    required: false,
    includeIfNull: false,
  )


  final String? approvalPin;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleUpdateRequest &&
      other.products == products &&
      other.serviceDiscounts == serviceDiscounts &&
      other.discount == discount &&
      other.creditToApply == creditToApply &&
      other.notes == notes &&
      other.approvalPin == approvalPin;

    @override
    int get hashCode =>
        products.hashCode +
        serviceDiscounts.hashCode +
        discount.hashCode +
        creditToApply.hashCode +
        notes.hashCode +
        approvalPin.hashCode;

  factory SaleUpdateRequest.fromJson(Map<String, dynamic> json) => _$SaleUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaleUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

