//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/base_catalog_service.dart';
import 'package:json_annotation/json_annotation.dart';

part 'base_catalog_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseCatalogRequest {
  /// Returns a new [BaseCatalogRequest] instance.
  BaseCatalogRequest({

    required  this.name,

     this.active = true,

    required  this.services,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Si no, los centros dejan de verlo en su alta guiada
  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;



  @JsonKey(
    
    name: r'services',
    required: true,
    includeIfNull: false,
  )


  final List<BaseCatalogService> services;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseCatalogRequest &&
      other.name == name &&
      other.active == active &&
      other.services == services;

    @override
    int get hashCode =>
        name.hashCode +
        active.hashCode +
        services.hashCode;

  factory BaseCatalogRequest.fromJson(Map<String, dynamic> json) => _$BaseCatalogRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BaseCatalogRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

