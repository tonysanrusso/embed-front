//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/base_catalog_service.dart';
import 'package:json_annotation/json_annotation.dart';

part 'base_catalog_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseCatalogResponse {
  /// Returns a new [BaseCatalogResponse] instance.
  BaseCatalogResponse({

    required  this.id,

    required  this.countryCode,

    required  this.centerType,

    required  this.name,

    required  this.active,

    required  this.services,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'countryCode',
    required: true,
    includeIfNull: false,
  )


  final String countryCode;



      /// Tipo de centro, por su codigo, de los dados de alta en la plataforma (`listCenterTypes`).
  @JsonKey(
    
    name: r'centerType',
    required: true,
    includeIfNull: false,
  )


  final String centerType;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;



  @JsonKey(
    
    name: r'services',
    required: true,
    includeIfNull: false,
  )


  final List<BaseCatalogService> services;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseCatalogResponse &&
      other.id == id &&
      other.countryCode == countryCode &&
      other.centerType == centerType &&
      other.name == name &&
      other.active == active &&
      other.services == services;

    @override
    int get hashCode =>
        id.hashCode +
        countryCode.hashCode +
        centerType.hashCode +
        name.hashCode +
        active.hashCode +
        services.hashCode;

  factory BaseCatalogResponse.fromJson(Map<String, dynamic> json) => _$BaseCatalogResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BaseCatalogResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

