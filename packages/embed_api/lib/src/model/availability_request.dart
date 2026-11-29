//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/availability_line_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'availability_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AvailabilityRequest {
  /// Returns a new [AvailabilityRequest] instance.
  AvailabilityRequest({

    required  this.date,

     this.clientId,

     this.appointmentId,

     this.fromNow = false,

    required  this.lines,
  });

      /// Dia, en la hora local de la sede
  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



      /// Clienta de la cita. Con ella el adelanto cuenta la regla de faltas del centro.
  @JsonKey(
    
    name: r'clientId',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;



      /// Cita que se esta moviendo. Lo que ella ocupa hoy no cuenta, asi que su propia hora sale como libre, y sus servicios valen aunque el catalogo ya no los ofrezca. Tiene que poder cambiarse todavia (`ERR-APT-4223` si no). El importe que se devuelve es el de reservarla hoy: al moverla, sus servicios conservan el precio que se fijo. 
  @JsonKey(
    
    name: r'appointmentId',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentId;



      /// Atencion sin cita: ademas de las horas de la rejilla, prueba este mismo minuto, que sale el primero si la cita cabe (solo si `date` es hoy). Y solo propone las horas que empiezan como mucho `walkInMaxWaitMinutes` despues de este momento: mas tarde ya no es atenderla, es darle cita. Otro dia no tiene ninguna. 
  @JsonKey(
    defaultValue: false,
    name: r'fromNow',
    required: false,
    includeIfNull: false,
  )


  final bool? fromNow;



      /// Los servicios, en el orden en que se haran
  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<AvailabilityLineRequest> lines;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AvailabilityRequest &&
      other.date == date &&
      other.clientId == clientId &&
      other.appointmentId == appointmentId &&
      other.fromNow == fromNow &&
      other.lines == lines;

    @override
    int get hashCode =>
        date.hashCode +
        clientId.hashCode +
        appointmentId.hashCode +
        fromNow.hashCode +
        lines.hashCode;

  factory AvailabilityRequest.fromJson(Map<String, dynamic> json) => _$AvailabilityRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AvailabilityRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

