//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'business_data.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BusinessData {
  /// Returns a new [BusinessData] instance.
  BusinessData({

    required  this.tradeName,

     this.legalName,

     this.taxId,

     this.taxRegimeCode,

     this.clientTerm,

     this.centerTypes,
  });

  @JsonKey(
    
    name: r'tradeName',
    required: true,
    includeIfNull: false,
  )


  final String tradeName;



      /// Razon social
  @JsonKey(
    
    name: r'legalName',
    required: false,
    includeIfNull: false,
  )


  final String? legalName;



      /// Documento del contribuyente (en Peru, RUC)
  @JsonKey(
    
    name: r'taxId',
    required: false,
    includeIfNull: false,
  )


  final String? taxId;



      /// Regimen tributario, de los del pais del centro. Decide que comprobantes puede emitir.
  @JsonKey(
    
    name: r'taxRegimeCode',
    required: false,
    includeIfNull: false,
  )


  final String? taxRegimeCode;



      /// Como llama el centro a quien atiende, por el codigo de uno de los terminos que la plataforma ofrece (`getBusinessDataOptions`). Al guardar sin el, conserva el que tenia. 
  @JsonKey(
    
    name: r'clientTerm',
    required: false,
    includeIfNull: false,
  )


  final String? clientTerm;



      /// A que se dedica el centro: los codigos de sus tipos, de los que la plataforma ofrece (`getBusinessDataOptions`). Puede ser de varios a la vez - estetica y peluqueria -; no hay un tipo «mixto». Guardar sustituye la lista entera; vacia, aun no lo ha dicho. 
  @JsonKey(
    
    name: r'centerTypes',
    required: false,
    includeIfNull: false,
  )


  final Set<String>? centerTypes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BusinessData &&
      other.tradeName == tradeName &&
      other.legalName == legalName &&
      other.taxId == taxId &&
      other.taxRegimeCode == taxRegimeCode &&
      other.clientTerm == clientTerm &&
      other.centerTypes == centerTypes;

    @override
    int get hashCode =>
        tradeName.hashCode +
        legalName.hashCode +
        taxId.hashCode +
        taxRegimeCode.hashCode +
        clientTerm.hashCode +
        centerTypes.hashCode;

  factory BusinessData.fromJson(Map<String, dynamic> json) => _$BusinessDataFromJson(json);

  Map<String, dynamic> toJson() => _$BusinessDataToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

