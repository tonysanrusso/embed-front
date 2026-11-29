//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/template_question.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_content.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateContent {
  /// Returns a new [TemplateContent] instance.
  TemplateContent({

     this.body,

     this.questions,
  });

      /// Texto del documento. En un cuestionario es una introduccion opcional.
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


  final List<TemplateQuestion>? questions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateContent &&
      other.body == body &&
      other.questions == questions;

    @override
    int get hashCode =>
        body.hashCode +
        questions.hashCode;

  factory TemplateContent.fromJson(Map<String, dynamic> json) => _$TemplateContentFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateContentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

