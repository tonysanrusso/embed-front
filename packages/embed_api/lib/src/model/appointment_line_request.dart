//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'appointment_line_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentLineRequest {
  /// Returns a new [AppointmentLineRequest] instance.
  AppointmentLineRequest({

     this.id,

    required  this.serviceId,

     this.variantId,

    required  this.professionalId,

     this.roomId,

     this.startsAt,
  });

      /// Al cambiar una cita, identifica una linea que se conserva. Sin el, la linea es nueva.
  @JsonKey(
    
    name: r'id',
    required: false,
    includeIfNull: false,
  )


  final String? id;



  @JsonKey(
    
    name: r'serviceId',
    required: true,
    includeIfNull: false,
  )


  final String serviceId;



      /// Variante del servicio, si se reserva una
  @JsonKey(
    
    name: r'variantId',
    required: false,
    includeIfNull: false,
  )


  final String? variantId;



      /// Tiene que estar habilitada para el servicio
  @JsonKey(
    
    name: r'professionalId',
    required: true,
    includeIfNull: false,
  )


  final String professionalId;



      /// Una de las cabinas validas para el servicio. No se indica si el servicio no usa cabina.
  @JsonKey(
    
    name: r'roomId',
    required: false,
    includeIfNull: false,
  )


  final String? roomId;



      /// Hora de inicio. Si falta, la linea empieza cuando acaba la anterior. La primera la lleva siempre.
  @JsonKey(
    
    name: r'startsAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? startsAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentLineRequest &&
      other.id == id &&
      other.serviceId == serviceId &&
      other.variantId == variantId &&
      other.professionalId == professionalId &&
      other.roomId == roomId &&
      other.startsAt == startsAt;

    @override
    int get hashCode =>
        id.hashCode +
        serviceId.hashCode +
        variantId.hashCode +
        professionalId.hashCode +
        roomId.hashCode +
        startsAt.hashCode;

  factory AppointmentLineRequest.fromJson(Map<String, dynamic> json) => _$AppointmentLineRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentLineRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

