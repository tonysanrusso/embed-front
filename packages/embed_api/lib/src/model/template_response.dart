//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/template_version_response.dart';
import 'package:embed_api/src/model/template_type.dart';
import 'package:embed_api/src/model/template_origin.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateResponse {
  /// Returns a new [TemplateResponse] instance.
  TemplateResponse({

    required  this.id,

    required  this.type,

    required  this.name,

    required  this.origin,

    required  this.active,

    required  this.usable,

    required  this.baseUpdateAvailable,

     this.consentValidityMonths,

     this.current,

     this.draft,
  });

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


  final TemplateType type;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'origin',
    required: true,
    includeIfNull: false,
  )


  final TemplateOrigin origin;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;



      /// Se puede usar - esta activa y tiene una version publicada
  @JsonKey(
    
    name: r'usable',
    required: true,
    includeIfNull: false,
  )


  final bool usable;



      /// La plataforma ha publicado una version de la plantilla base posterior a la copiada
  @JsonKey(
    
    name: r'baseUpdateAvailable',
    required: true,
    includeIfNull: false,
  )


  final bool baseUpdateAvailable;



      /// Solo en un consentimiento. Los meses que vale una vez firmado para un servicio. Falta si se firma en cada cita. 
  @JsonKey(
    
    name: r'consentValidityMonths',
    required: false,
    includeIfNull: false,
  )


  final int? consentValidityMonths;



      /// La version en uso. Falta mientras la plantilla solo tiene un borrador.
  @JsonKey(
    
    name: r'current',
    required: false,
    includeIfNull: false,
  )


  final TemplateVersionResponse? current;



      /// El borrador en edicion, si hay
  @JsonKey(
    
    name: r'draft',
    required: false,
    includeIfNull: false,
  )


  final TemplateVersionResponse? draft;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateResponse &&
      other.id == id &&
      other.type == type &&
      other.name == name &&
      other.origin == origin &&
      other.active == active &&
      other.usable == usable &&
      other.baseUpdateAvailable == baseUpdateAvailable &&
      other.consentValidityMonths == consentValidityMonths &&
      other.current == current &&
      other.draft == draft;

    @override
    int get hashCode =>
        id.hashCode +
        type.hashCode +
        name.hashCode +
        origin.hashCode +
        active.hashCode +
        usable.hashCode +
        baseUpdateAvailable.hashCode +
        consentValidityMonths.hashCode +
        current.hashCode +
        draft.hashCode;

  factory TemplateResponse.fromJson(Map<String, dynamic> json) => _$TemplateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

