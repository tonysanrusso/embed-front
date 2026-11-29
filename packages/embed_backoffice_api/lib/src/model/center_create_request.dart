//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'center_create_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterCreateRequest {
  /// Returns a new [CenterCreateRequest] instance.
  CenterCreateRequest({

    required  this.tradeName,

    required  this.countryCode,

    required  this.ownerName,

    required  this.ownerEmail,

     this.ownerPhone,

     this.trialEndsOn,

     this.internalNotes,
  });

      /// Nombre comercial
  @JsonKey(
    
    name: r'tradeName',
    required: true,
    includeIfNull: false,
  )


  final String tradeName;



      /// Pais del centro, ISO 3166-1 alfa-2. Debe estar dado de alta en la plataforma.
  @JsonKey(
    
    name: r'countryCode',
    required: true,
    includeIfNull: false,
  )


  final String countryCode;



      /// Nombre del dueno, que sera el primer administrador del centro
  @JsonKey(
    
    name: r'ownerName',
    required: true,
    includeIfNull: false,
  )


  final String ownerName;



  @JsonKey(
    
    name: r'ownerEmail',
    required: true,
    includeIfNull: false,
  )


  final String ownerEmail;



      /// Con prefijo de pais
  @JsonKey(
    
    name: r'ownerPhone',
    required: false,
    includeIfNull: false,
  )


  final String? ownerPhone;



      /// Fin de la prueba. Si falta, hoy mas los dias de prueba por defecto.
  @JsonKey(
    
    name: r'trialEndsOn',
    required: false,
    includeIfNull: false,
  )


  final String? trialEndsOn;



      /// Notas del panel. El centro no las ve.
  @JsonKey(
    
    name: r'internalNotes',
    required: false,
    includeIfNull: false,
  )


  final String? internalNotes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterCreateRequest &&
      other.tradeName == tradeName &&
      other.countryCode == countryCode &&
      other.ownerName == ownerName &&
      other.ownerEmail == ownerEmail &&
      other.ownerPhone == ownerPhone &&
      other.trialEndsOn == trialEndsOn &&
      other.internalNotes == internalNotes;

    @override
    int get hashCode =>
        tradeName.hashCode +
        countryCode.hashCode +
        ownerName.hashCode +
        ownerEmail.hashCode +
        ownerPhone.hashCode +
        trialEndsOn.hashCode +
        internalNotes.hashCode;

  factory CenterCreateRequest.fromJson(Map<String, dynamic> json) => _$CenterCreateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CenterCreateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

