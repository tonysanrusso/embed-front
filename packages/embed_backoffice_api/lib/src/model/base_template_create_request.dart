//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/base_template_content.dart';
import 'package:embed_backoffice_api/src/model/base_template_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'base_template_create_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseTemplateCreateRequest {
  /// Returns a new [BaseTemplateCreateRequest] instance.
  BaseTemplateCreateRequest({

    required  this.countryCode,

    required  this.type,

    required  this.name,

    required  this.content,
  });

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
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final BaseTemplateContent content;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseTemplateCreateRequest &&
      other.countryCode == countryCode &&
      other.type == type &&
      other.name == name &&
      other.content == content;

    @override
    int get hashCode =>
        countryCode.hashCode +
        type.hashCode +
        name.hashCode +
        content.hashCode;

  factory BaseTemplateCreateRequest.fromJson(Map<String, dynamic> json) => _$BaseTemplateCreateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BaseTemplateCreateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

