//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/offline_action_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'offline_action_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OfflineActionRequest {
  /// Returns a new [OfflineActionRequest] instance.
  OfflineActionRequest({

    required  this.id,

    required  this.type,

    required  this.appointmentId,

     this.lineId,

    required  this.occurredAt,

     this.pin,

     this.alertsAcknowledged = false,
  });

      /// Lo genera la tablet al registrar la accion. Identifica la accion: si llega dos veces, la segunda no se aplica de nuevo y devuelve el mismo resultado. 
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final OfflineActionType type;



  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



      /// El servicio de la cita. Obligatorio al iniciar o finalizar; no va al marcar la llegada.
  @JsonKey(
    
    name: r'lineId',
    required: false,
    includeIfNull: false,
  )


  final String? lineId;



      /// Cuando ocurrio de verdad, segun la tablet. Es la hora real que queda en el servicio.
  @JsonKey(
    
    name: r'occurredAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime occurredAt;



      /// PIN de la profesional, tecleado sin conexion. Solo hace falta para iniciar un servicio con consentimiento: equivale a su firma y se comprueba al sincronizar. 
  @JsonKey(
    
    name: r'pin',
    required: false,
    includeIfNull: false,
  )


  final String? pin;



      /// Al iniciar un servicio, quien lo hizo confirmo en la tablet que las alertas de la clienta se habian tenido en cuenta. Si las tiene y falta, la accion se rechaza (`ERR-CLN-4230`), igual que con conexion. 
  @JsonKey(
    defaultValue: false,
    name: r'alertsAcknowledged',
    required: false,
    includeIfNull: false,
  )


  final bool? alertsAcknowledged;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OfflineActionRequest &&
      other.id == id &&
      other.type == type &&
      other.appointmentId == appointmentId &&
      other.lineId == lineId &&
      other.occurredAt == occurredAt &&
      other.pin == pin &&
      other.alertsAcknowledged == alertsAcknowledged;

    @override
    int get hashCode =>
        id.hashCode +
        type.hashCode +
        appointmentId.hashCode +
        lineId.hashCode +
        occurredAt.hashCode +
        pin.hashCode +
        alertsAcknowledged.hashCode;

  factory OfflineActionRequest.fromJson(Map<String, dynamic> json) => _$OfflineActionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$OfflineActionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

