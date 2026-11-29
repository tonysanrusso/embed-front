//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'level_price.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LevelPrice {
  /// Returns a new [LevelPrice] instance.
  LevelPrice({

    required  this.levelId,

    required  this.price,

     this.durationMinutes,
  });

  @JsonKey(
    
    name: r'levelId',
    required: true,
    includeIfNull: false,
  )


  final String levelId;



          // minimum: 0
  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final num price;



      /// Duracion para ese nivel. No se admite en un servicio por fases.
          // minimum: 1
          // maximum: 1440
  @JsonKey(
    
    name: r'durationMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? durationMinutes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LevelPrice &&
      other.levelId == levelId &&
      other.price == price &&
      other.durationMinutes == durationMinutes;

    @override
    int get hashCode =>
        levelId.hashCode +
        price.hashCode +
        durationMinutes.hashCode;

  factory LevelPrice.fromJson(Map<String, dynamic> json) => _$LevelPriceFromJson(json);

  Map<String, dynamic> toJson() => _$LevelPriceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

