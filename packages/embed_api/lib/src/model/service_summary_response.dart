//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'service_summary_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ServiceSummaryResponse {
  /// Returns a new [ServiceSummaryResponse] instance.
  ServiceSummaryResponse({

    required  this.id,

    required  this.categoryId,

    required  this.name,

    required  this.basePrice,

    required  this.currency,

     this.durationMinutes,

    required  this.hasVariants,

    required  this.phased,

    required  this.walkInAllowed,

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
    
    name: r'basePrice',
    required: true,
    includeIfNull: false,
  )


  final num basePrice;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'durationMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? durationMinutes;



  @JsonKey(
    
    name: r'hasVariants',
    required: true,
    includeIfNull: false,
  )


  final bool hasVariants;



      /// El servicio va por fases de trabajo y espera
  @JsonKey(
    
    name: r'phased',
    required: true,
    includeIfNull: false,
  )


  final bool phased;



      /// No exige ningun registro, asi que puede recibirlo alguien de paso, sin ficha
  @JsonKey(
    
    name: r'walkInAllowed',
    required: true,
    includeIfNull: false,
  )


  final bool walkInAllowed;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ServiceSummaryResponse &&
      other.id == id &&
      other.categoryId == categoryId &&
      other.name == name &&
      other.basePrice == basePrice &&
      other.currency == currency &&
      other.durationMinutes == durationMinutes &&
      other.hasVariants == hasVariants &&
      other.phased == phased &&
      other.walkInAllowed == walkInAllowed &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        categoryId.hashCode +
        name.hashCode +
        basePrice.hashCode +
        currency.hashCode +
        durationMinutes.hashCode +
        hasVariants.hashCode +
        phased.hashCode +
        walkInAllowed.hashCode +
        active.hashCode;

  factory ServiceSummaryResponse.fromJson(Map<String, dynamic> json) => _$ServiceSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceSummaryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

