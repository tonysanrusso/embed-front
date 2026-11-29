//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/template_content.dart';
import 'package:embed_api/src/model/template_type.dart';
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

    required  this.type,

    required  this.name,

    required  this.versionNumber,

    required  this.content,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final TemplateType type;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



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


  final TemplateContent content;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseTemplateResponse &&
      other.id == id &&
      other.type == type &&
      other.name == name &&
      other.versionNumber == versionNumber &&
      other.content == content;

    @override
    int get hashCode =>
        id.hashCode +
        type.hashCode +
        name.hashCode +
        versionNumber.hashCode +
        content.hashCode;

  factory BaseTemplateResponse.fromJson(Map<String, dynamic> json) => _$BaseTemplateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BaseTemplateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

