//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'base_catalog_service.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseCatalogService {
  /// Returns a new [BaseCatalogService] instance.
  BaseCatalogService({

     this.id,

    required  this.categoryName,

    required  this.name,

    required  this.durationMinutes,
  });

  @JsonKey(
    
    name: r'id',
    required: false,
    includeIfNull: false,
  )


  final String? id;



  @JsonKey(
    
    name: r'categoryName',
    required: true,
    includeIfNull: false,
  )


  final String categoryName;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



          // minimum: 1
          // maximum: 1440
  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseCatalogService &&
      other.id == id &&
      other.categoryName == categoryName &&
      other.name == name &&
      other.durationMinutes == durationMinutes;

    @override
    int get hashCode =>
        id.hashCode +
        categoryName.hashCode +
        name.hashCode +
        durationMinutes.hashCode;

  factory BaseCatalogService.fromJson(Map<String, dynamic> json) => _$BaseCatalogServiceFromJson(json);

  Map<String, dynamic> toJson() => _$BaseCatalogServiceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

