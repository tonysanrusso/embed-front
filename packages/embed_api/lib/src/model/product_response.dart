//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'product_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductResponse {
  /// Returns a new [ProductResponse] instance.
  ProductResponse({

    required  this.id,

    required  this.categoryId,

    required  this.name,

    required  this.price,

    required  this.currency,

    required  this.taxTypeId,

    required  this.sortOrder,

    required  this.active,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'categoryId',
    required: true,
    includeIfNull: false,
  )


  final String categoryId;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final num price;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'taxTypeId',
    required: true,
    includeIfNull: false,
  )


  final String taxTypeId;



  @JsonKey(
    
    name: r'sortOrder',
    required: true,
    includeIfNull: false,
  )


  final int sortOrder;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductResponse &&
      other.id == id &&
      other.categoryId == categoryId &&
      other.name == name &&
      other.price == price &&
      other.currency == currency &&
      other.taxTypeId == taxTypeId &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        categoryId.hashCode +
        name.hashCode +
        price.hashCode +
        currency.hashCode +
        taxTypeId.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory ProductResponse.fromJson(Map<String, dynamic> json) => _$ProductResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProductResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

