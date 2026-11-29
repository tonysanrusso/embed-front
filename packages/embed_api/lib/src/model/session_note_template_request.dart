//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/session_note_field.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_note_template_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionNoteTemplateRequest {
  /// Returns a new [SessionNoteTemplateRequest] instance.
  SessionNoteTemplateRequest({

    required  this.name,

     this.active = true,

    required  this.fields,
  });

      /// Unico en el centro
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;



  @JsonKey(
    
    name: r'fields',
    required: true,
    includeIfNull: false,
  )


  final List<SessionNoteField> fields;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionNoteTemplateRequest &&
      other.name == name &&
      other.active == active &&
      other.fields == fields;

    @override
    int get hashCode =>
        name.hashCode +
        active.hashCode +
        fields.hashCode;

  factory SessionNoteTemplateRequest.fromJson(Map<String, dynamic> json) => _$SessionNoteTemplateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SessionNoteTemplateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

