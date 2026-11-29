//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'base_template_question.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseTemplateQuestion {
  /// Returns a new [BaseTemplateQuestion] instance.
  BaseTemplateQuestion({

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



      /// YES_NO, si o no. CHOICE, una opcion de una lista. TEXT, texto libre.
  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final BaseTemplateQuestionTypeEnum type;



  @JsonKey(
    
    name: r'options',
    required: false,
    includeIfNull: false,
  )


  final List<String>? options;



      /// Respuestas que se marcan como alerta en la ficha de la clienta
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
    bool operator ==(Object other) => identical(this, other) || other is BaseTemplateQuestion &&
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

  factory BaseTemplateQuestion.fromJson(Map<String, dynamic> json) => _$BaseTemplateQuestionFromJson(json);

  Map<String, dynamic> toJson() => _$BaseTemplateQuestionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// YES_NO, si o no. CHOICE, una opcion de una lista. TEXT, texto libre.
enum BaseTemplateQuestionTypeEnum {
@JsonValue(r'YES_NO')
YES_NO(r'YES_NO'),
@JsonValue(r'CHOICE')
CHOICE(r'CHOICE'),
@JsonValue(r'TEXT')
TEXT(r'TEXT');

const BaseTemplateQuestionTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


