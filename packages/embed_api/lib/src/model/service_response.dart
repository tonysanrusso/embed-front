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

part 'service_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ServiceResponse {
  /// Returns a new [ServiceResponse] instance.
  ServiceResponse({

    required  this.id,

    required  this.categoryId,

    required  this.name,

     this.internalDescription,

    required  this.basePrice,

    required  this.currency,

    required  this.taxTypeId,

     this.durationMinutes,

    required  this.cleanupMinutes,

    required  this.cleanupOccupiesProfessional,

    required  this.depositType,

     this.depositValue,

    required  this.registrationLevel,

    required  this.requiresHealthQuestionnaire,

    required  this.photosPolicy,

     this.minDaysBetweenSessions,

     this.consentTemplateId,

     this.treatmentQuestionsTemplateId,

     this.sessionNoteTemplateId,

    required  this.sortOrder,

    required  this.active,

    required  this.phases,

    required  this.variants,

    required  this.roomIds,

    required  this.equipmentIds,

    required  this.professionalIds,

    required  this.levelPrices,

    required  this.professionalPrices,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'categoryId',
    required: true,
    includeIfNull: false,
  )


  final String categoryId;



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



  @JsonKey(
    
    name: r'basePrice',
    required: true,
    includeIfNull: false,
  )


  final num basePrice;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'taxTypeId',
    required: true,
    includeIfNull: false,
  )


  final String taxTypeId;



  @JsonKey(
    
    name: r'durationMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? durationMinutes;



  @JsonKey(
    
    name: r'cleanupMinutes',
    required: true,
    includeIfNull: false,
  )


  final int cleanupMinutes;



  @JsonKey(
    
    name: r'cleanupOccupiesProfessional',
    required: true,
    includeIfNull: false,
  )


  final bool cleanupOccupiesProfessional;



  @JsonKey(
    
    name: r'depositType',
    required: true,
    includeIfNull: false,
  )


  final DepositType depositType;



  @JsonKey(
    
    name: r'depositValue',
    required: false,
    includeIfNull: false,
  )


  final num? depositValue;



  @JsonKey(
    
    name: r'registrationLevel',
    required: true,
    includeIfNull: false,
  )


  final RegistrationLevel registrationLevel;



  @JsonKey(
    
    name: r'requiresHealthQuestionnaire',
    required: true,
    includeIfNull: false,
  )


  final bool requiresHealthQuestionnaire;



  @JsonKey(
    
    name: r'photosPolicy',
    required: true,
    includeIfNull: false,
  )


  final PhotosPolicy photosPolicy;



  @JsonKey(
    
    name: r'minDaysBetweenSessions',
    required: false,
    includeIfNull: false,
  )


  final int? minDaysBetweenSessions;



  @JsonKey(
    
    name: r'consentTemplateId',
    required: false,
    includeIfNull: false,
  )


  final String? consentTemplateId;



  @JsonKey(
    
    name: r'treatmentQuestionsTemplateId',
    required: false,
    includeIfNull: false,
  )


  final String? treatmentQuestionsTemplateId;



  @JsonKey(
    
    name: r'sessionNoteTemplateId',
    required: false,
    includeIfNull: false,
  )


  final String? sessionNoteTemplateId;



  @JsonKey(
    
    name: r'sortOrder',
    required: true,
    includeIfNull: false,
  )


  final int sortOrder;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;



  @JsonKey(
    
    name: r'phases',
    required: true,
    includeIfNull: false,
  )


  final List<ServicePhase> phases;



  @JsonKey(
    
    name: r'variants',
    required: true,
    includeIfNull: false,
  )


  final List<ServiceVariant> variants;



  @JsonKey(
    
    name: r'roomIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> roomIds;



  @JsonKey(
    
    name: r'equipmentIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> equipmentIds;



  @JsonKey(
    
    name: r'professionalIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> professionalIds;



  @JsonKey(
    
    name: r'levelPrices',
    required: true,
    includeIfNull: false,
  )


  final List<LevelPrice> levelPrices;



  @JsonKey(
    
    name: r'professionalPrices',
    required: true,
    includeIfNull: false,
  )


  final List<ProfessionalPrice> professionalPrices;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ServiceResponse &&
      other.id == id &&
      other.categoryId == categoryId &&
      other.name == name &&
      other.internalDescription == internalDescription &&
      other.basePrice == basePrice &&
      other.currency == currency &&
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
        id.hashCode +
        categoryId.hashCode +
        name.hashCode +
        internalDescription.hashCode +
        basePrice.hashCode +
        currency.hashCode +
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

  factory ServiceResponse.fromJson(Map<String, dynamic> json) => _$ServiceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

