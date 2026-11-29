//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/note_field_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_note_field.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionNoteField {
  /// Returns a new [SessionNoteField] instance.
  SessionNoteField({

    required  this.label,

    required  this.type,

     this.options,

     this.required_ = false,
  });

  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final NoteFieldType type;



      /// Opciones de un campo SELECT. Los demas no llevan.
  @JsonKey(
    
    name: r'options',
    required: false,
    includeIfNull: false,
  )


  final List<String>? options;



  @JsonKey(
    defaultValue: false,
    name: r'required',
    required: false,
    includeIfNull: false,
  )


  final bool? required_;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionNoteField &&
      other.label == label &&
      other.type == type &&
      other.options == options &&
      other.required_ == required_;

    @override
    int get hashCode =>
        label.hashCode +
        type.hashCode +
        options.hashCode +
        required_.hashCode;

  factory SessionNoteField.fromJson(Map<String, dynamic> json) => _$SessionNoteFieldFromJson(json);

  Map<String, dynamic> toJson() => _$SessionNoteFieldToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

