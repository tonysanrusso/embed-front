//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/note_field_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_note_value.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionNoteValue {
  /// Returns a new [SessionNoteValue] instance.
  SessionNoteValue({

    required  this.label,

     this.type,

     this.value,
  });

  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'type',
    required: false,
    includeIfNull: false,
  )


  final NoteFieldType? type;



  @JsonKey(
    
    name: r'value',
    required: false,
    includeIfNull: false,
  )


  final String? value;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionNoteValue &&
      other.label == label &&
      other.type == type &&
      other.value == value;

    @override
    int get hashCode =>
        label.hashCode +
        type.hashCode +
        value.hashCode;

  factory SessionNoteValue.fromJson(Map<String, dynamic> json) => _$SessionNoteValueFromJson(json);

  Map<String, dynamic> toJson() => _$SessionNoteValueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

