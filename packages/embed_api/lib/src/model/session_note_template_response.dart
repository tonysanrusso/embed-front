//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/session_note_field.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_note_template_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionNoteTemplateResponse {
  /// Returns a new [SessionNoteTemplateResponse] instance.
  SessionNoteTemplateResponse({

    required  this.id,

    required  this.name,

    required  this.active,

    required  this.fields,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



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
    
    name: r'fields',
    required: true,
    includeIfNull: false,
  )


  final List<SessionNoteField> fields;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionNoteTemplateResponse &&
      other.id == id &&
      other.name == name &&
      other.active == active &&
      other.fields == fields;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        active.hashCode +
        fields.hashCode;

  factory SessionNoteTemplateResponse.fromJson(Map<String, dynamic> json) => _$SessionNoteTemplateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SessionNoteTemplateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

