//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'pending_note_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PendingNoteResponse {
  /// Returns a new [PendingNoteResponse] instance.
  PendingNoteResponse({

    required  this.appointmentId,

    required  this.lineId,

    required  this.serviceId,

    required  this.date,

    required  this.startsAt,

     this.clientName,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



      /// El servicio de la cita al que le falta la nota
  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



  @JsonKey(
    
    name: r'serviceId',
    required: true,
    includeIfNull: false,
  )


  final String serviceId;



      /// El dia de la cita, en la hora local de la sede
  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



      /// Cuando estaba previsto el servicio
  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



      /// No viene si la cita era de alguien de paso
  @JsonKey(
    
    name: r'clientName',
    required: false,
    includeIfNull: false,
  )


  final String? clientName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PendingNoteResponse &&
      other.appointmentId == appointmentId &&
      other.lineId == lineId &&
      other.serviceId == serviceId &&
      other.date == date &&
      other.startsAt == startsAt &&
      other.clientName == clientName;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        lineId.hashCode +
        serviceId.hashCode +
        date.hashCode +
        startsAt.hashCode +
        clientName.hashCode;

  factory PendingNoteResponse.fromJson(Map<String, dynamic> json) => _$PendingNoteResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PendingNoteResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

