//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/question_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_question.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateQuestion {
  /// Returns a new [TemplateQuestion] instance.
  TemplateQuestion({

    required  this.id,

    required  this.text,

    required  this.type,

     this.options,

     this.alertOn,

     this.required_ = false,
  });

      /// Identificador estable dentro de la plantilla. Con el se guardan las respuestas.
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final QuestionType type;



      /// Opciones de una pregunta CHOICE. Las demas no llevan.
  @JsonKey(
    
    name: r'options',
    required: false,
    includeIfNull: false,
  )


  final List<String>? options;



      /// Respuestas que se marcan como alerta en la ficha de la clienta. En una pregunta YES_NO, `YES` o `NO`; en una CHOICE, alguna de sus opciones. 
  @JsonKey(
    
    name: r'alertOn',
    required: false,
    includeIfNull: false,
  )


  final List<String>? alertOn;



  @JsonKey(
    defaultValue: false,
    name: r'required',
    required: false,
    includeIfNull: false,
  )


  final bool? required_;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateQuestion &&
      other.id == id &&
      other.text == text &&
      other.type == type &&
      other.options == options &&
      other.alertOn == alertOn &&
      other.required_ == required_;

    @override
    int get hashCode =>
        id.hashCode +
        text.hashCode +
        type.hashCode +
        options.hashCode +
        alertOn.hashCode +
        required_.hashCode;

  factory TemplateQuestion.fromJson(Map<String, dynamic> json) => _$TemplateQuestionFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateQuestionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

