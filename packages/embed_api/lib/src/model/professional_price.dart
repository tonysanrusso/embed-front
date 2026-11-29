//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'professional_price.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProfessionalPrice {
  /// Returns a new [ProfessionalPrice] instance.
  ProfessionalPrice({

    required  this.employeeId,

    required  this.price,

     this.durationMinutes,
  });

  @JsonKey(
    
    name: r'employeeId',
    required: true,
    includeIfNull: false,
  )


  final String employeeId;



          // minimum: 0
  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final num price;



      /// Duracion para esa profesional. No se admite en un servicio por fases.
          // minimum: 1
          // maximum: 1440
  @JsonKey(
    
    name: r'durationMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? durationMinutes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProfessionalPrice &&
      other.employeeId == employeeId &&
      other.price == price &&
      other.durationMinutes == durationMinutes;

    @override
    int get hashCode =>
        employeeId.hashCode +
        price.hashCode +
        durationMinutes.hashCode;

  factory ProfessionalPrice.fromJson(Map<String, dynamic> json) => _$ProfessionalPriceFromJson(json);

  Map<String, dynamic> toJson() => _$ProfessionalPriceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

