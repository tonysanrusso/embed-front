//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/session_note_field.dart';
import 'package:embed_api/src/model/session_note_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_note_form_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionNoteFormResponse {
  /// Returns a new [SessionNoteFormResponse] instance.
  SessionNoteFormResponse({

     this.templateId,

    required  this.fields,

     this.note,
  });

      /// Plantilla de notas del servicio. Falta si la nota es un texto libre.
  @JsonKey(
    
    name: r'templateId',
    required: false,
    includeIfNull: false,
  )


  final String? templateId;



      /// Los campos de la plantilla. Vacia si la nota es un texto libre.
  @JsonKey(
    
    name: r'fields',
    required: true,
    includeIfNull: false,
  )


  final List<SessionNoteField> fields;



      /// La nota ya guardada, pendiente o terminada. Falta si aun no hay.
  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: false,
  )


  final SessionNoteResponse? note;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionNoteFormResponse &&
      other.templateId == templateId &&
      other.fields == fields &&
      other.note == note;

    @override
    int get hashCode =>
        templateId.hashCode +
        fields.hashCode +
        note.hashCode;

  factory SessionNoteFormResponse.fromJson(Map<String, dynamic> json) => _$SessionNoteFormResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SessionNoteFormResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

