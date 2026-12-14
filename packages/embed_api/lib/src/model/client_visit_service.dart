//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/consent_cover.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_visit_service.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientVisitService {
  /// Returns a new [ClientVisitService] instance.
  ClientVisitService({

    required  this.lineId,

    required  this.name,

    required  this.professionalName,

    required  this.performed,

     this.notPerformedReason,

     this.consentCover,
  });

      /// El servicio dentro de la cita. Con el van su nota de sesion, su consentimiento, sus fotos y sus respuestas 
  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



      /// El servicio y, si la tiene, su variante
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'professionalName',
    required: true,
    includeIfNull: false,
  )


  final String professionalName;



      /// Si no, se marco como no realizado
  @JsonKey(
    
    name: r'performed',
    required: true,
    includeIfNull: false,
  )


  final bool performed;



      /// Por que no se realizo. Falta si se realizo.
  @JsonKey(
    
    name: r'notPerformedReason',
    required: false,
    includeIfNull: false,
  )


  final String? notPerformedReason;



      /// El consentimiento firmado otro dia que seguia valiendo cuando llego: por eso en esta cita no firmo. Falta si no hubo ninguno. 
  @JsonKey(
    
    name: r'consentCover',
    required: false,
    includeIfNull: false,
  )


  final ConsentCover? consentCover;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientVisitService &&
      other.lineId == lineId &&
      other.name == name &&
      other.professionalName == professionalName &&
      other.performed == performed &&
      other.notPerformedReason == notPerformedReason &&
      other.consentCover == consentCover;

    @override
    int get hashCode =>
        lineId.hashCode +
        name.hashCode +
        professionalName.hashCode +
        performed.hashCode +
        notPerformedReason.hashCode +
        consentCover.hashCode;

  factory ClientVisitService.fromJson(Map<String, dynamic> json) => _$ClientVisitServiceFromJson(json);

  Map<String, dynamic> toJson() => _$ClientVisitServiceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

