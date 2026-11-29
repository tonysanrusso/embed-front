//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/sale_line_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_line_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleLineResponse {
  /// Returns a new [SaleLineResponse] instance.
  SaleLineResponse({

    required  this.id,

    required  this.type,

     this.appointmentLineId,

     this.serviceId,

     this.variantId,

     this.productId,

     this.professionalId,

    required  this.description,

    required  this.quantity,

    required  this.unitPrice,

    required  this.lineDiscount,

    required  this.discountAmount,

    required  this.taxRate,

    required  this.taxBase,

    required  this.taxAmount,

    required  this.total,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final SaleLineType type;



      /// El servicio de la cita que se cobra
  @JsonKey(
    
    name: r'appointmentLineId',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentLineId;



  @JsonKey(
    
    name: r'serviceId',
    required: false,
    includeIfNull: false,
  )


  final String? serviceId;



  @JsonKey(
    
    name: r'variantId',
    required: false,
    includeIfNull: false,
  )


  final String? variantId;



  @JsonKey(
    
    name: r'productId',
    required: false,
    includeIfNull: false,
  )


  final String? productId;



      /// Quien hizo el servicio o vendio el producto
  @JsonKey(
    
    name: r'professionalId',
    required: false,
    includeIfNull: false,
  )


  final String? professionalId;



  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: false,
  )


  final String description;



  @JsonKey(
    
    name: r'quantity',
    required: true,
    includeIfNull: false,
  )


  final num quantity;



      /// Precio por unidad, con el impuesto incluido. En un servicio, el fijado al reservar.
  @JsonKey(
    
    name: r'unitPrice',
    required: true,
    includeIfNull: false,
  )


  final num unitPrice;



      /// Descuento propio de la linea
  @JsonKey(
    
    name: r'lineDiscount',
    required: true,
    includeIfNull: false,
  )


  final num lineDiscount;



      /// Todo lo descontado en la linea - el suyo y su parte del descuento sobre el total
  @JsonKey(
    
    name: r'discountAmount',
    required: true,
    includeIfNull: false,
  )


  final num discountAmount;



      /// Tipo impositivo, en tanto por uno
  @JsonKey(
    
    name: r'taxRate',
    required: true,
    includeIfNull: false,
  )


  final num taxRate;



  @JsonKey(
    
    name: r'taxBase',
    required: true,
    includeIfNull: false,
  )


  final num taxBase;



  @JsonKey(
    
    name: r'taxAmount',
    required: true,
    includeIfNull: false,
  )


  final num taxAmount;



  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final num total;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleLineResponse &&
      other.id == id &&
      other.type == type &&
      other.appointmentLineId == appointmentLineId &&
      other.serviceId == serviceId &&
      other.variantId == variantId &&
      other.productId == productId &&
      other.professionalId == professionalId &&
      other.description == description &&
      other.quantity == quantity &&
      other.unitPrice == unitPrice &&
      other.lineDiscount == lineDiscount &&
      other.discountAmount == discountAmount &&
      other.taxRate == taxRate &&
      other.taxBase == taxBase &&
      other.taxAmount == taxAmount &&
      other.total == total;

    @override
    int get hashCode =>
        id.hashCode +
        type.hashCode +
        appointmentLineId.hashCode +
        serviceId.hashCode +
        variantId.hashCode +
        productId.hashCode +
        professionalId.hashCode +
        description.hashCode +
        quantity.hashCode +
        unitPrice.hashCode +
        lineDiscount.hashCode +
        discountAmount.hashCode +
        taxRate.hashCode +
        taxBase.hashCode +
        taxAmount.hashCode +
        total.hashCode;

  factory SaleLineResponse.fromJson(Map<String, dynamic> json) => _$SaleLineResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SaleLineResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

