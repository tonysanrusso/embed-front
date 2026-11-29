//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'product_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductRequest {
  /// Returns a new [ProductRequest] instance.
  ProductRequest({

    required  this.categoryId,

    required  this.name,

    required  this.price,

     this.taxTypeId,

     this.sortOrder = 0,

     this.active = true,
  });

      /// Categoria de productos activa
  @JsonKey(
    
    name: r'categoryId',
    required: true,
    includeIfNull: false,
  )


  final String categoryId;



      /// Unico dentro de su categoria
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



          // minimum: 0
  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final num price;



      /// Impuesto del pais del centro. Si falta al crear, se usa el del pais por defecto; si falta al actualizar, se conserva el que tenia. 
  @JsonKey(
    
    name: r'taxTypeId',
    required: false,
    includeIfNull: false,
  )


  final String? taxTypeId;



          // minimum: 0
          // maximum: 999
  @JsonKey(
    defaultValue: 0,
    name: r'sortOrder',
    required: false,
    includeIfNull: false,
  )


  final int? sortOrder;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductRequest &&
      other.categoryId == categoryId &&
      other.name == name &&
      other.price == price &&
      other.taxTypeId == taxTypeId &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        categoryId.hashCode +
        name.hashCode +
        price.hashCode +
        taxTypeId.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory ProductRequest.fromJson(Map<String, dynamic> json) => _$ProductRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ProductRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

