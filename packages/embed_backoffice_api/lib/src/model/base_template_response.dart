//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/base_template_content.dart';
import 'package:embed_backoffice_api/src/model/base_template_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'base_template_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseTemplateResponse {
  /// Returns a new [BaseTemplateResponse] instance.
  BaseTemplateResponse({

    required  this.id,

    required  this.countryCode,

    required  this.type,

    required  this.name,

    required  this.active,

    required  this.versionNumber,

    required  this.content,

    required  this.publishedAt,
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



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final BaseTemplateType type;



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
    
    name: r'versionNumber',
    required: true,
    includeIfNull: false,
  )


  final int versionNumber;



  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final BaseTemplateContent content;



  @JsonKey(
    
    name: r'publishedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime publishedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseTemplateResponse &&
      other.id == id &&
      other.countryCode == countryCode &&
      other.type == type &&
      other.name == name &&
      other.active == active &&
      other.versionNumber == versionNumber &&
      other.content == content &&
      other.publishedAt == publishedAt;

    @override
    int get hashCode =>
        id.hashCode +
        countryCode.hashCode +
        type.hashCode +
        name.hashCode +
        active.hashCode +
        versionNumber.hashCode +
        content.hashCode +
        publishedAt.hashCode;

  factory BaseTemplateResponse.fromJson(Map<String, dynamic> json) => _$BaseTemplateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BaseTemplateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

