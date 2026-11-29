//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/base_template_content.dart';
import 'package:json_annotation/json_annotation.dart';

part 'base_template_version_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseTemplateVersionRequest {
  /// Returns a new [BaseTemplateVersionRequest] instance.
  BaseTemplateVersionRequest({

    required  this.content,
  });

  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final BaseTemplateContent content;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseTemplateVersionRequest &&
      other.content == content;

    @override
    int get hashCode =>
        content.hashCode;

  factory BaseTemplateVersionRequest.fromJson(Map<String, dynamic> json) => _$BaseTemplateVersionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BaseTemplateVersionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

