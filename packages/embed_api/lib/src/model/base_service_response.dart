//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'base_service_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseServiceResponse {
  /// Returns a new [BaseServiceResponse] instance.
  BaseServiceResponse({

    required  this.id,

    required  this.catalogName,

    required  this.categoryName,

    required  this.name,

    required  this.durationMinutes,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'catalogName',
    required: true,
    includeIfNull: false,
  )


  final String catalogName;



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



  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseServiceResponse &&
      other.id == id &&
      other.catalogName == catalogName &&
      other.categoryName == categoryName &&
      other.name == name &&
      other.durationMinutes == durationMinutes;

    @override
    int get hashCode =>
        id.hashCode +
        catalogName.hashCode +
        categoryName.hashCode +
        name.hashCode +
        durationMinutes.hashCode;

  factory BaseServiceResponse.fromJson(Map<String, dynamic> json) => _$BaseServiceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BaseServiceResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

