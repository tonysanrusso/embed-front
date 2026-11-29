//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'country_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CountryResponse {
  /// Returns a new [CountryResponse] instance.
  CountryResponse({

    required  this.code,

    required  this.name,

    required  this.currency,
  });

      /// Codigo ISO 3166-1 alfa-2
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Moneda ISO 4217 de los centros del pais
  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CountryResponse &&
      other.code == code &&
      other.name == name &&
      other.currency == currency;

    @override
    int get hashCode =>
        code.hashCode +
        name.hashCode +
        currency.hashCode;

  factory CountryResponse.fromJson(Map<String, dynamic> json) => _$CountryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CountryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

