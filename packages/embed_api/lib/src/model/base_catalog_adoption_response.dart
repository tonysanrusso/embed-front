//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'base_catalog_adoption_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseCatalogAdoptionResponse {
  /// Returns a new [BaseCatalogAdoptionResponse] instance.
  BaseCatalogAdoptionResponse({

    required  this.created,
  });

      /// Servicios creados. Los que ya existian con ese nombre no se repiten.
  @JsonKey(
    
    name: r'created',
    required: true,
    includeIfNull: false,
  )


  final int created;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseCatalogAdoptionResponse &&
      other.created == created;

    @override
    int get hashCode =>
        created.hashCode;

  factory BaseCatalogAdoptionResponse.fromJson(Map<String, dynamic> json) => _$BaseCatalogAdoptionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BaseCatalogAdoptionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

