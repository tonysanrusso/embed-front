//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/discount.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_service_discount.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleServiceDiscount {
  /// Returns a new [SaleServiceDiscount] instance.
  SaleServiceDiscount({

    required  this.appointmentLineId,

    required  this.discount,
  });

  @JsonKey(
    
    name: r'appointmentLineId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentLineId;



  @JsonKey(
    
    name: r'discount',
    required: true,
    includeIfNull: false,
  )


  final Discount discount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleServiceDiscount &&
      other.appointmentLineId == appointmentLineId &&
      other.discount == discount;

    @override
    int get hashCode =>
        appointmentLineId.hashCode +
        discount.hashCode;

  factory SaleServiceDiscount.fromJson(Map<String, dynamic> json) => _$SaleServiceDiscountFromJson(json);

  Map<String, dynamic> toJson() => _$SaleServiceDiscountToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

