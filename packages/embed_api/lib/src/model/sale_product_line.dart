//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/discount.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_product_line.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleProductLine {
  /// Returns a new [SaleProductLine] instance.
  SaleProductLine({

    required  this.productId,

     this.quantity = 1,

     this.professionalId,

     this.discount,
  });

  @JsonKey(
    
    name: r'productId',
    required: true,
    includeIfNull: false,
  )


  final String productId;



          // minimum: 0
  @JsonKey(
    defaultValue: 1,
    name: r'quantity',
    required: false,
    includeIfNull: false,
  )


  final num? quantity;



      /// Quien lo vendio
  @JsonKey(
    
    name: r'professionalId',
    required: false,
    includeIfNull: false,
  )


  final String? professionalId;



  @JsonKey(
    
    name: r'discount',
    required: false,
    includeIfNull: false,
  )


  final Discount? discount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleProductLine &&
      other.productId == productId &&
      other.quantity == quantity &&
      other.professionalId == professionalId &&
      other.discount == discount;

    @override
    int get hashCode =>
        productId.hashCode +
        quantity.hashCode +
        professionalId.hashCode +
        discount.hashCode;

  factory SaleProductLine.fromJson(Map<String, dynamic> json) => _$SaleProductLineFromJson(json);

  Map<String, dynamic> toJson() => _$SaleProductLineToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

