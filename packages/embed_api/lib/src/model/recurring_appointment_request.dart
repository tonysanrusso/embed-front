//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_line_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recurring_appointment_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RecurringAppointmentRequest {
  /// Returns a new [RecurringAppointmentRequest] instance.
  RecurringAppointmentRequest({

    required  this.clientId,

     this.notes,

    required  this.lines,

    required  this.everyWeeks,

    required  this.occurrences,
  });

  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



      /// Los servicios de la primera cita; las demas los repiten
  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<AppointmentLineRequest> lines;



      /// Cada cuantas semanas se repite
          // minimum: 1
          // maximum: 52
  @JsonKey(
    
    name: r'everyWeeks',
    required: true,
    includeIfNull: false,
  )


  final int everyWeeks;



      /// Cuantas citas, contando la primera
          // minimum: 2
          // maximum: 52
  @JsonKey(
    
    name: r'occurrences',
    required: true,
    includeIfNull: false,
  )


  final int occurrences;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RecurringAppointmentRequest &&
      other.clientId == clientId &&
      other.notes == notes &&
      other.lines == lines &&
      other.everyWeeks == everyWeeks &&
      other.occurrences == occurrences;

    @override
    int get hashCode =>
        clientId.hashCode +
        notes.hashCode +
        lines.hashCode +
        everyWeeks.hashCode +
        occurrences.hashCode;

  factory RecurringAppointmentRequest.fromJson(Map<String, dynamic> json) => _$RecurringAppointmentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RecurringAppointmentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

