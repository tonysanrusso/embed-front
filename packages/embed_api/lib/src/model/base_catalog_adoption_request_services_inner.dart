//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'base_catalog_adoption_request_services_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseCatalogAdoptionRequestServicesInner {
  /// Returns a new [BaseCatalogAdoptionRequestServicesInner] instance.
  BaseCatalogAdoptionRequestServicesInner({

    required  this.baseServiceId,

    required  this.price,
  });

  @JsonKey(
    
    name: r'baseServiceId',
    required: true,
    includeIfNull: false,
  )


  final String baseServiceId;



      /// Precio del servicio en el centro, con impuesto incluido
          // minimum: 0
  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final num price;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseCatalogAdoptionRequestServicesInner &&
      other.baseServiceId == baseServiceId &&
      other.price == price;

    @override
    int get hashCode =>
        baseServiceId.hashCode +
        price.hashCode;

  factory BaseCatalogAdoptionRequestServicesInner.fromJson(Map<String, dynamic> json) => _$BaseCatalogAdoptionRequestServicesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$BaseCatalogAdoptionRequestServicesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

