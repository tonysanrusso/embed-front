//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_line_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentRequest {
  /// Returns a new [AppointmentRequest] instance.
  AppointmentRequest({

     this.clientId,

     this.notes,

    required  this.lines,
  });

      /// Clienta registrada. Obligatoria al reservar; al cambiar la cita no se tiene en cuenta.
  @JsonKey(
    
    name: r'clientId',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<AppointmentLineRequest> lines;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentRequest &&
      other.clientId == clientId &&
      other.notes == notes &&
      other.lines == lines;

    @override
    int get hashCode =>
        clientId.hashCode +
        notes.hashCode +
        lines.hashCode;

  factory AppointmentRequest.fromJson(Map<String, dynamic> json) => _$AppointmentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

