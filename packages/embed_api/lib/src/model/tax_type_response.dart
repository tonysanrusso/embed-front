//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'tax_type_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TaxTypeResponse {
  /// Returns a new [TaxTypeResponse] instance.
  TaxTypeResponse({

    required  this.id,

    required  this.name,

    required  this.rate,

    required  this.preferred,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// El tipo, como fraccion - 0.18 es el 18 %
  @JsonKey(
    
    name: r'rate',
    required: true,
    includeIfNull: false,
  )


  final num rate;



      /// El que se pone si no se dice otro
  @JsonKey(
    
    name: r'preferred',
    required: true,
    includeIfNull: false,
  )


  final bool preferred;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TaxTypeResponse &&
      other.id == id &&
      other.name == name &&
      other.rate == rate &&
      other.preferred == preferred;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        rate.hashCode +
        preferred.hashCode;

  factory TaxTypeResponse.fromJson(Map<String, dynamic> json) => _$TaxTypeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TaxTypeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

