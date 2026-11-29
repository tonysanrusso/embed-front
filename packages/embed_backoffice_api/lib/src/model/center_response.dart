//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_status.dart';
import 'package:embed_backoffice_api/src/model/center_module.dart';
import 'package:embed_backoffice_api/src/model/billing_mode.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterResponse {
  /// Returns a new [CenterResponse] instance.
  CenterResponse({

    required  this.id,

    required  this.tradeName,

     this.legalName,

     this.taxId,

     this.centerTypes,

    required  this.countryCode,

    required  this.locale,

    required  this.currency,

    required  this.status,

     this.trialEndsOn,

     this.paidUntil,

    required  this.billingMode,

     this.ownerName,

    required  this.ownerEmail,

     this.ownerPhone,

     this.internalNotes,

    required  this.modules,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'tradeName',
    required: true,
    includeIfNull: false,
  )


  final String tradeName;



      /// Razon social. La completa el centro en su alta guiada.
  @JsonKey(
    
    name: r'legalName',
    required: false,
    includeIfNull: false,
  )


  final String? legalName;



      /// Identificador fiscal (en Peru, el RUC). Lo completa el centro en su alta guiada.
  @JsonKey(
    
    name: r'taxId',
    required: false,
    includeIfNull: false,
  )


  final String? taxId;



      /// A que se dedica, por los codigos de sus tipos de centro. Los elige el centro en su alta guiada.
  @JsonKey(
    
    name: r'centerTypes',
    required: false,
    includeIfNull: false,
  )


  final List<String>? centerTypes;



  @JsonKey(
    
    name: r'countryCode',
    required: true,
    includeIfNull: false,
  )


  final String countryCode;



  @JsonKey(
    
    name: r'locale',
    required: true,
    includeIfNull: false,
  )


  final String locale;



      /// Moneda ISO 4217
  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final CenterStatus status;



  @JsonKey(
    
    name: r'trialEndsOn',
    required: false,
    includeIfNull: false,
  )


  final String? trialEndsOn;



  @JsonKey(
    
    name: r'paidUntil',
    required: false,
    includeIfNull: false,
  )


  final String? paidUntil;



  @JsonKey(
    
    name: r'billingMode',
    required: true,
    includeIfNull: false,
  )


  final BillingMode billingMode;



  @JsonKey(
    
    name: r'ownerName',
    required: false,
    includeIfNull: false,
  )


  final String? ownerName;



  @JsonKey(
    
    name: r'ownerEmail',
    required: true,
    includeIfNull: false,
  )


  final String ownerEmail;



  @JsonKey(
    
    name: r'ownerPhone',
    required: false,
    includeIfNull: false,
  )


  final String? ownerPhone;



  @JsonKey(
    
    name: r'internalNotes',
    required: false,
    includeIfNull: false,
  )


  final String? internalNotes;



      /// Todos los modulos activables, con su estado
  @JsonKey(
    
    name: r'modules',
    required: true,
    includeIfNull: false,
  )


  final List<CenterModule> modules;



      /// Fecha de alta
  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterResponse &&
      other.id == id &&
      other.tradeName == tradeName &&
      other.legalName == legalName &&
      other.taxId == taxId &&
      other.centerTypes == centerTypes &&
      other.countryCode == countryCode &&
      other.locale == locale &&
      other.currency == currency &&
      other.status == status &&
      other.trialEndsOn == trialEndsOn &&
      other.paidUntil == paidUntil &&
      other.billingMode == billingMode &&
      other.ownerName == ownerName &&
      other.ownerEmail == ownerEmail &&
      other.ownerPhone == ownerPhone &&
      other.internalNotes == internalNotes &&
      other.modules == modules &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        tradeName.hashCode +
        legalName.hashCode +
        taxId.hashCode +
        centerTypes.hashCode +
        countryCode.hashCode +
        locale.hashCode +
        currency.hashCode +
        status.hashCode +
        trialEndsOn.hashCode +
        paidUntil.hashCode +
        billingMode.hashCode +
        ownerName.hashCode +
        ownerEmail.hashCode +
        ownerPhone.hashCode +
        internalNotes.hashCode +
        modules.hashCode +
        createdAt.hashCode;

  factory CenterResponse.fromJson(Map<String, dynamic> json) => _$CenterResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CenterResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

