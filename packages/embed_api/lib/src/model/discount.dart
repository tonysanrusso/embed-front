//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/discount_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'discount.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Discount {
  /// Returns a new [Discount] instance.
  Discount({

    required  this.type,

    required  this.value,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final DiscountType type;



      /// Porcentaje de hasta 100, o importe
          // minimum: 0
  @JsonKey(
    
    name: r'value',
    required: true,
    includeIfNull: false,
  )


  final num value;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Discount &&
      other.type == type &&
      other.value == value;

    @override
    int get hashCode =>
        type.hashCode +
        value.hashCode;

  factory Discount.fromJson(Map<String, dynamic> json) => _$DiscountFromJson(json);

  Map<String, dynamic> toJson() => _$DiscountToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

