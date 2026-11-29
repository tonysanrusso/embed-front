//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/photos_policy.dart';
import 'package:embed_api/src/model/registration_level.dart';
import 'package:embed_api/src/model/service_phase.dart';
import 'package:embed_api/src/model/service_variant.dart';
import 'package:embed_api/src/model/deposit_type.dart';
import 'package:embed_api/src/model/professional_price.dart';
import 'package:embed_api/src/model/level_price.dart';
import 'package:json_annotation/json_annotation.dart';

part 'service_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ServiceRequest {
  /// Returns a new [ServiceRequest] instance.
  ServiceRequest({

    required  this.categoryId,

    required  this.name,

     this.internalDescription,

    required  this.basePrice,

     this.taxTypeId,

     this.durationMinutes,

     this.cleanupMinutes = 0,

     this.cleanupOccupiesProfessional = false,

     this.depositType = DepositType.NONE,

     this.depositValue,

     this.registrationLevel = RegistrationLevel.WALK_IN,

     this.requiresHealthQuestionnaire = false,

     this.photosPolicy = PhotosPolicy.NONE,

     this.minDaysBetweenSessions,

     this.consentTemplateId,

     this.treatmentQuestionsTemplateId,

     this.sessionNoteTemplateId,

     this.sortOrder = 0,

     this.active = true,

     this.phases,

     this.variants,

     this.roomIds,

     this.equipmentIds,

     this.professionalIds,

     this.levelPrices,

     this.professionalPrices,
  });

      /// Categoria de servicios activa
  @JsonKey(
    
    name: r'categoryId',
    required: true,
    includeIfNull: false,
  )


  final String categoryId;



      /// Unico dentro de su categoria
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'internalDescription',
    required: false,
    includeIfNull: false,
  )


  final String? internalDescription;



          // minimum: 0
  @JsonKey(
    
    name: r'basePrice',
    required: true,
    includeIfNull: false,
  )


  final num basePrice;



      /// Impuesto del pais del centro. Si falta al crear, se usa el del pais por defecto; si falta al actualizar, se conserva el que tenia. 
  @JsonKey(
    
    name: r'taxTypeId',
    required: false,
    includeIfNull: false,
  )


  final String? taxTypeId;



      /// Obligatoria salvo que el servicio vaya por fases o la pongan sus variantes
          // minimum: 1
          // maximum: 1440
  @JsonKey(
    
    name: r'durationMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? durationMinutes;



      /// Preparacion o limpieza posterior. Mantiene ocupados la cabina y el equipo.
          // minimum: 0
          // maximum: 240
  @JsonKey(
    defaultValue: 0,
    name: r'cleanupMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? cleanupMinutes;



  @JsonKey(
    defaultValue: false,
    name: r'cleanupOccupiesProfessional',
    required: false,
    includeIfNull: false,
  )


  final bool? cleanupOccupiesProfessional;



  @JsonKey(
    defaultValue: DepositType.NONE,
    name: r'depositType',
    required: false,
    includeIfNull: false,
  )


  final DepositType? depositType;



      /// Importe si FIXED; porcentaje hasta 100 si PERCENT; no se indica si NONE
          // minimum: 0
  @JsonKey(
    
    name: r'depositValue',
    required: false,
    includeIfNull: false,
  )


  final num? depositValue;



  @JsonKey(
    defaultValue: RegistrationLevel.WALK_IN,
    name: r'registrationLevel',
    required: false,
    includeIfNull: false,
  )


  final RegistrationLevel? registrationLevel;



  @JsonKey(
    defaultValue: false,
    name: r'requiresHealthQuestionnaire',
    required: false,
    includeIfNull: false,
  )


  final bool? requiresHealthQuestionnaire;



  @JsonKey(
    defaultValue: PhotosPolicy.NONE,
    name: r'photosPolicy',
    required: false,
    includeIfNull: false,
  )


  final PhotosPolicy? photosPolicy;



      /// Reservar antes da un aviso, no bloquea
          // minimum: 1
          // maximum: 3650
  @JsonKey(
    
    name: r'minDaysBetweenSessions',
    required: false,
    includeIfNull: false,
  )


  final int? minDaysBetweenSessions;



      /// Plantilla de consentimiento, publicada y activa. Con ella el servicio no empieza sin firmarlo en cada cita, y pasa a exigir registro completo. 
  @JsonKey(
    
    name: r'consentTemplateId',
    required: false,
    includeIfNull: false,
  )


  final String? consentTemplateId;



      /// Preguntas propias del tratamiento, publicadas y activas. Se anaden al cuestionario de salud, que el servicio pasa a exigir. 
  @JsonKey(
    
    name: r'treatmentQuestionsTemplateId',
    required: false,
    includeIfNull: false,
  )


  final String? treatmentQuestionsTemplateId;



      /// Plantilla de notas de sesion activa. Sin ella, la nota es un texto libre.
  @JsonKey(
    
    name: r'sessionNoteTemplateId',
    required: false,
    includeIfNull: false,
  )


  final String? sessionNoteTemplateId;



          // minimum: 0
          // maximum: 999
  @JsonKey(
    defaultValue: 0,
    name: r'sortOrder',
    required: false,
    includeIfNull: false,
  )


  final int? sortOrder;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;



      /// Si tiene fases, la primera y la ultima son de trabajo
  @JsonKey(
    
    name: r'phases',
    required: false,
    includeIfNull: false,
  )


  final List<ServicePhase>? phases;



  @JsonKey(
    
    name: r'variants',
    required: false,
    includeIfNull: false,
  )


  final List<ServiceVariant>? variants;



      /// Cabinas en las que puede hacerse
  @JsonKey(
    
    name: r'roomIds',
    required: false,
    includeIfNull: false,
  )


  final Set<String>? roomIds;



      /// Equipos que necesita. La agenda los reserva todos.
  @JsonKey(
    
    name: r'equipmentIds',
    required: false,
    includeIfNull: false,
  )


  final Set<String>? equipmentIds;



      /// Profesionales habilitadas
  @JsonKey(
    
    name: r'professionalIds',
    required: false,
    includeIfNull: false,
  )


  final Set<String>? professionalIds;



  @JsonKey(
    
    name: r'levelPrices',
    required: false,
    includeIfNull: false,
  )


  final List<LevelPrice>? levelPrices;



  @JsonKey(
    
    name: r'professionalPrices',
    required: false,
    includeIfNull: false,
  )


  final List<ProfessionalPrice>? professionalPrices;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ServiceRequest &&
      other.categoryId == categoryId &&
      other.name == name &&
      other.internalDescription == internalDescription &&
      other.basePrice == basePrice &&
      other.taxTypeId == taxTypeId &&
      other.durationMinutes == durationMinutes &&
      other.cleanupMinutes == cleanupMinutes &&
      other.cleanupOccupiesProfessional == cleanupOccupiesProfessional &&
      other.depositType == depositType &&
      other.depositValue == depositValue &&
      other.registrationLevel == registrationLevel &&
      other.requiresHealthQuestionnaire == requiresHealthQuestionnaire &&
      other.photosPolicy == photosPolicy &&
      other.minDaysBetweenSessions == minDaysBetweenSessions &&
      other.consentTemplateId == consentTemplateId &&
      other.treatmentQuestionsTemplateId == treatmentQuestionsTemplateId &&
      other.sessionNoteTemplateId == sessionNoteTemplateId &&
      other.sortOrder == sortOrder &&
      other.active == active &&
      other.phases == phases &&
      other.variants == variants &&
      other.roomIds == roomIds &&
      other.equipmentIds == equipmentIds &&
      other.professionalIds == professionalIds &&
      other.levelPrices == levelPrices &&
      other.professionalPrices == professionalPrices;

    @override
    int get hashCode =>
        categoryId.hashCode +
        name.hashCode +
        internalDescription.hashCode +
        basePrice.hashCode +
        taxTypeId.hashCode +
        durationMinutes.hashCode +
        cleanupMinutes.hashCode +
        cleanupOccupiesProfessional.hashCode +
        depositType.hashCode +
        depositValue.hashCode +
        registrationLevel.hashCode +
        requiresHealthQuestionnaire.hashCode +
        photosPolicy.hashCode +
        minDaysBetweenSessions.hashCode +
        consentTemplateId.hashCode +
        treatmentQuestionsTemplateId.hashCode +
        sessionNoteTemplateId.hashCode +
        sortOrder.hashCode +
        active.hashCode +
        phases.hashCode +
        variants.hashCode +
        roomIds.hashCode +
        equipmentIds.hashCode +
        professionalIds.hashCode +
        levelPrices.hashCode +
        professionalPrices.hashCode;

  factory ServiceRequest.fromJson(Map<String, dynamic> json) => _$ServiceRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

