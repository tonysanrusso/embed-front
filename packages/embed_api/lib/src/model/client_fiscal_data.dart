//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_fiscal_data.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientFiscalData {
  /// Returns a new [ClientFiscalData] instance.
  ClientFiscalData({

     this.documentType,

    required  this.taxId,

    required  this.legalName,

     this.address,

     this.isDefault = false,
  });

      /// Codigo del tipo de documento del contribuyente en el pais del centro. Si falta, el tipo de empresa por defecto del pais (en Peru, RUC). 
  @JsonKey(
    
    name: r'documentType',
    required: false,
    includeIfNull: false,
  )


  final String? documentType;



  @JsonKey(
    
    name: r'taxId',
    required: true,
    includeIfNull: false,
  )


  final String taxId;



      /// Razon social
  @JsonKey(
    
    name: r'legalName',
    required: true,
    includeIfNull: false,
  )


  final String legalName;



  @JsonKey(
    
    name: r'address',
    required: false,
    includeIfNull: false,
  )


  final String? address;



      /// Los que la caja propone al emitir un comprobante. Solo unos pueden serlo.
  @JsonKey(
    defaultValue: false,
    name: r'isDefault',
    required: false,
    includeIfNull: false,
  )


  final bool? isDefault;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientFiscalData &&
      other.documentType == documentType &&
      other.taxId == taxId &&
      other.legalName == legalName &&
      other.address == address &&
      other.isDefault == isDefault;

    @override
    int get hashCode =>
        documentType.hashCode +
        taxId.hashCode +
        legalName.hashCode +
        address.hashCode +
        isDefault.hashCode;

  factory ClientFiscalData.fromJson(Map<String, dynamic> json) => _$ClientFiscalDataFromJson(json);

  Map<String, dynamic> toJson() => _$ClientFiscalDataToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

