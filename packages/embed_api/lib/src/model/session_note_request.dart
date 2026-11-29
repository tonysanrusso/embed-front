//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/session_note_value.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_note_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionNoteRequest {
  /// Returns a new [SessionNoteRequest] instance.
  SessionNoteRequest({

     this.values,

     this.freeText,

     this.complete = true,
  });

      /// Los campos de la plantilla del servicio, por etiqueta. Sin plantilla no se envian.
  @JsonKey(
    
    name: r'values',
    required: false,
    includeIfNull: false,
  )


  final List<SessionNoteValue>? values;



  @JsonKey(
    
    name: r'freeText',
    required: false,
    includeIfNull: false,
  )


  final String? freeText;



      /// La nota se da por terminada. Con false queda pendiente.
  @JsonKey(
    defaultValue: true,
    name: r'complete',
    required: false,
    includeIfNull: false,
  )


  final bool? complete;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionNoteRequest &&
      other.values == values &&
      other.freeText == freeText &&
      other.complete == complete;

    @override
    int get hashCode =>
        values.hashCode +
        freeText.hashCode +
        complete.hashCode;

  factory SessionNoteRequest.fromJson(Map<String, dynamic> json) => _$SessionNoteRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SessionNoteRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

