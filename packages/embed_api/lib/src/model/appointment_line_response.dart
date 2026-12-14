//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_phase.dart';
import 'package:embed_api/src/model/consent_cover.dart';
import 'package:embed_api/src/model/appointment_line_status.dart';
import 'package:embed_api/src/model/price_source.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_line_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentLineResponse {
  /// Returns a new [AppointmentLineResponse] instance.
  AppointmentLineResponse({

    required  this.id,

    required  this.serviceId,

     this.variantId,

     this.variantName,

    required  this.professionalId,

     this.roomId,

     this.roomName,

    required  this.equipmentIds,

    required  this.plannedStart,

    required  this.plannedEnd,

    required  this.cleanupMinutes,

    required  this.price,

    required  this.priceSource,

    required  this.depositAmount,

    required  this.status,

     this.actualStart,

     this.actualEnd,

     this.notPerformedReason,

    required  this.phases,

    required  this.requiresConsent,

     this.consentCover,

     this.unbooked,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'serviceId',
    required: true,
    includeIfNull: false,
  )


  final String serviceId;



  @JsonKey(
    
    name: r'variantId',
    required: false,
    includeIfNull: false,
  )


  final String? variantId;



      /// El nombre de su variante. No viene si el servicio no lleva variante.
  @JsonKey(
    
    name: r'variantName',
    required: false,
    includeIfNull: false,
  )


  final String? variantName;



  @JsonKey(
    
    name: r'professionalId',
    required: true,
    includeIfNull: false,
  )


  final String professionalId;



  @JsonKey(
    
    name: r'roomId',
    required: false,
    includeIfNull: false,
  )


  final String? roomId;



      /// El nombre del espacio que ocupa. No viene si no ocupa ninguno.
  @JsonKey(
    
    name: r'roomName',
    required: false,
    includeIfNull: false,
  )


  final String? roomName;



      /// Equipos que el servicio reserva
  @JsonKey(
    
    name: r'equipmentIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> equipmentIds;



  @JsonKey(
    
    name: r'plannedStart',
    required: true,
    includeIfNull: false,
  )


  final DateTime plannedStart;



      /// Fin previsto del servicio, sin la limpieza
  @JsonKey(
    
    name: r'plannedEnd',
    required: true,
    includeIfNull: false,
  )


  final DateTime plannedEnd;



      /// Limpieza posterior. La cabina y los equipos siguen ocupados ese tiempo.
  @JsonKey(
    
    name: r'cleanupMinutes',
    required: true,
    includeIfNull: false,
  )


  final int cleanupMinutes;



      /// Precio fijado al reservar. Un cambio posterior del catalogo no lo altera.
  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final num price;



  @JsonKey(
    
    name: r'priceSource',
    required: true,
    includeIfNull: false,
  )


  final PriceSource priceSource;



      /// Adelanto que este servicio aporta al de la cita
  @JsonKey(
    
    name: r'depositAmount',
    required: true,
    includeIfNull: false,
  )


  final num depositAmount;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final AppointmentLineStatus status;



  @JsonKey(
    
    name: r'actualStart',
    required: false,
    includeIfNull: false,
  )


  final DateTime? actualStart;



  @JsonKey(
    
    name: r'actualEnd',
    required: false,
    includeIfNull: false,
  )


  final DateTime? actualEnd;



  @JsonKey(
    
    name: r'notPerformedReason',
    required: false,
    includeIfNull: false,
  )


  final String? notPerformedReason;



      /// Vacia si el servicio no va por fases
  @JsonKey(
    
    name: r'phases',
    required: true,
    includeIfNull: false,
  )


  final List<AppointmentPhase> phases;



      /// El servicio no puede empezar sin su consentimiento firmado en esta cita, y solo lo inicia su profesional, con su PIN. Hasta que la clienta llega es lo que el catalogo decia al reservar; al llegar se fija con lo que el catalogo exige ese dia, igual que el resto de los pasos de la cita. Es false tambien cuando lo cubre un consentimiento vigente (`consentCover`). 
  @JsonKey(
    
    name: r'requiresConsent',
    required: true,
    includeIfNull: false,
  )


  final bool requiresConsent;



      /// El consentimiento que la clienta ya firmo otro dia para este mismo servicio y que seguia valiendo al llegar: por eso en esta cita no firma, y el servicio se inicia como uno sin consentimiento. Falta si no hay ninguno. 
  @JsonKey(
    
    name: r'consentCover',
    required: false,
    includeIfNull: false,
  )


  final ConsentCover? consentCover;



      /// El servicio no estaba reservado: se anadio en caja porque ya se habia hecho. Cuenta en el importe y en el historial, pero no ocupa hueco en la agenda. 
  @JsonKey(
    
    name: r'unbooked',
    required: false,
    includeIfNull: false,
  )


  final bool? unbooked;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentLineResponse &&
      other.id == id &&
      other.serviceId == serviceId &&
      other.variantId == variantId &&
      other.variantName == variantName &&
      other.professionalId == professionalId &&
      other.roomId == roomId &&
      other.roomName == roomName &&
      other.equipmentIds == equipmentIds &&
      other.plannedStart == plannedStart &&
      other.plannedEnd == plannedEnd &&
      other.cleanupMinutes == cleanupMinutes &&
      other.price == price &&
      other.priceSource == priceSource &&
      other.depositAmount == depositAmount &&
      other.status == status &&
      other.actualStart == actualStart &&
      other.actualEnd == actualEnd &&
      other.notPerformedReason == notPerformedReason &&
      other.phases == phases &&
      other.requiresConsent == requiresConsent &&
      other.consentCover == consentCover &&
      other.unbooked == unbooked;

    @override
    int get hashCode =>
        id.hashCode +
        serviceId.hashCode +
        variantId.hashCode +
        variantName.hashCode +
        professionalId.hashCode +
        roomId.hashCode +
        roomName.hashCode +
        equipmentIds.hashCode +
        plannedStart.hashCode +
        plannedEnd.hashCode +
        cleanupMinutes.hashCode +
        price.hashCode +
        priceSource.hashCode +
        depositAmount.hashCode +
        status.hashCode +
        actualStart.hashCode +
        actualEnd.hashCode +
        notPerformedReason.hashCode +
        phases.hashCode +
        requiresConsent.hashCode +
        consentCover.hashCode +
        unbooked.hashCode;

  factory AppointmentLineResponse.fromJson(Map<String, dynamic> json) => _$AppointmentLineResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentLineResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

