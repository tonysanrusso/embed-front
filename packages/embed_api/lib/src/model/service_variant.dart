//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/service_phase.dart';
import 'package:embed_api/src/model/professional_price.dart';
import 'package:embed_api/src/model/level_price.dart';
import 'package:json_annotation/json_annotation.dart';

part 'service_variant.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ServiceVariant {
  /// Returns a new [ServiceVariant] instance.
  ServiceVariant({

     this.id,

    required  this.name,

     this.durationMinutes,

     this.basePrice,

     this.active = true,

     this.phases,

     this.levelPrices,

     this.professionalPrices,
  });

      /// Al actualizar, identifica una variante existente. Sin el, se crea una nueva.
  @JsonKey(
    
    name: r'id',
    required: false,
    includeIfNull: false,
  )


  final String? id;



      /// Unico dentro del servicio
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Si falta, hereda la del servicio. No se indica si la variante va por fases.
          // minimum: 1
          // maximum: 1440
  @JsonKey(
    
    name: r'durationMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? durationMinutes;



      /// Si falta, hereda el precio base del servicio
          // minimum: 0
  @JsonKey(
    
    name: r'basePrice',
    required: false,
    includeIfNull: false,
  )


  final num? basePrice;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;



      /// Fases propias de la variante, que sustituyen a las del servicio
  @JsonKey(
    
    name: r'phases',
    required: false,
    includeIfNull: false,
  )


  final List<ServicePhase>? phases;



  @JsonKey(
    
    name: r'levelPrices',
    required: false,
    includeIfNull: false,
  )


  final List<LevelPrice>? levelPrices;



  @JsonKey(
    
    name: r'professionalPrices',
    required: false,
    includeIfNull: false,
  )


  final List<ProfessionalPrice>? professionalPrices;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ServiceVariant &&
      other.id == id &&
      other.name == name &&
      other.durationMinutes == durationMinutes &&
      other.basePrice == basePrice &&
      other.active == active &&
      other.phases == phases &&
      other.levelPrices == levelPrices &&
      other.professionalPrices == professionalPrices;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        durationMinutes.hashCode +
        basePrice.hashCode +
        active.hashCode +
        phases.hashCode +
        levelPrices.hashCode +
        professionalPrices.hashCode;

  factory ServiceVariant.fromJson(Map<String, dynamic> json) => _$ServiceVariantFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceVariantToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

