//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'agenda_changes_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AgendaChangesResponse {
  /// Returns a new [AgendaChangesResponse] instance.
  AgendaChangesResponse({

    required  this.cursor,

    required  this.appointmentIds,
  });

      /// Lo que hay que enviar en `since` la proxima vez
  @JsonKey(
    
    name: r'cursor',
    required: true,
    includeIfNull: false,
  )


  final DateTime cursor;



      /// Citas creadas o cambiadas, sin repetir. Para verlas se piden por su identificador.
  @JsonKey(
    
    name: r'appointmentIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> appointmentIds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AgendaChangesResponse &&
      other.cursor == cursor &&
      other.appointmentIds == appointmentIds;

    @override
    int get hashCode =>
        cursor.hashCode +
        appointmentIds.hashCode;

  factory AgendaChangesResponse.fromJson(Map<String, dynamic> json) => _$AgendaChangesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AgendaChangesResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

