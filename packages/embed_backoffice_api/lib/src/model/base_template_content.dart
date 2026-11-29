//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/base_template_question.dart';
import 'package:json_annotation/json_annotation.dart';

part 'base_template_content.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseTemplateContent {
  /// Returns a new [BaseTemplateContent] instance.
  BaseTemplateContent({

     this.body,

     this.questions,
  });

  @JsonKey(
    
    name: r'body',
    required: false,
    includeIfNull: false,
  )


  final String? body;



  @JsonKey(
    
    name: r'questions',
    required: false,
    includeIfNull: false,
  )


  final List<BaseTemplateQuestion>? questions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseTemplateContent &&
      other.body == body &&
      other.questions == questions;

    @override
    int get hashCode =>
        body.hashCode +
        questions.hashCode;

  factory BaseTemplateContent.fromJson(Map<String, dynamic> json) => _$BaseTemplateContentFromJson(json);

  Map<String, dynamic> toJson() => _$BaseTemplateContentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

