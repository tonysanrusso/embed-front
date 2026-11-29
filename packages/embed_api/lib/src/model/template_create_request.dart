//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/template_content.dart';
import 'package:embed_api/src/model/template_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_create_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateCreateRequest {
  /// Returns a new [TemplateCreateRequest] instance.
  TemplateCreateRequest({

     this.baseTemplateId,

     this.type,

     this.name,

     this.content,
  });

  @JsonKey(
    
    name: r'baseTemplateId',
    required: false,
    includeIfNull: false,
  )


  final String? baseTemplateId;



  @JsonKey(
    
    name: r'type',
    required: false,
    includeIfNull: false,
  )


  final TemplateType? type;



      /// Unico entre las plantillas de su tipo
  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



  @JsonKey(
    
    name: r'content',
    required: false,
    includeIfNull: false,
  )


  final TemplateContent? content;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateCreateRequest &&
      other.baseTemplateId == baseTemplateId &&
      other.type == type &&
      other.name == name &&
      other.content == content;

    @override
    int get hashCode =>
        baseTemplateId.hashCode +
        type.hashCode +
        name.hashCode +
        content.hashCode;

  factory TemplateCreateRequest.fromJson(Map<String, dynamic> json) => _$TemplateCreateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateCreateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

