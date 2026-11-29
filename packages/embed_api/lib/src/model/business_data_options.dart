//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/center_type_option.dart';
import 'package:embed_api/src/model/tax_regime_option.dart';
import 'package:embed_api/src/model/client_term_option.dart';
import 'package:json_annotation/json_annotation.dart';

part 'business_data_options.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BusinessDataOptions {
  /// Returns a new [BusinessDataOptions] instance.
  BusinessDataOptions({

    required  this.clientTerms,

    required  this.centerTypes,

    required  this.taxRegimes,

     this.taxIdName,

    required  this.taxIdDigitsOnly,
  });

      /// Los terminos entre los que el centro elige como llamar a quien atiende, en el orden en que se ofrecen, y el que ya tenga aunque la plataforma lo haya retirado. 
  @JsonKey(
    
    name: r'clientTerms',
    required: true,
    includeIfNull: false,
  )


  final List<ClientTermOption> clientTerms;



      /// Los tipos de centro en uso, en el orden en que se ofrecen, y los que el centro ya tenga aunque la plataforma los haya retirado. 
  @JsonKey(
    
    name: r'centerTypes',
    required: true,
    includeIfNull: false,
  )


  final List<CenterTypeOption> centerTypes;



  @JsonKey(
    
    name: r'taxRegimes',
    required: true,
    includeIfNull: false,
  )


  final List<TaxRegimeOption> taxRegimes;



      /// Como se llama en el pais el documento del contribuyente
  @JsonKey(
    
    name: r'taxIdName',
    required: false,
    includeIfNull: false,
  )


  final String? taxIdName;



      /// Ese documento se escribe solo con cifras
  @JsonKey(
    
    name: r'taxIdDigitsOnly',
    required: true,
    includeIfNull: false,
  )


  final bool taxIdDigitsOnly;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BusinessDataOptions &&
      other.clientTerms == clientTerms &&
      other.centerTypes == centerTypes &&
      other.taxRegimes == taxRegimes &&
      other.taxIdName == taxIdName &&
      other.taxIdDigitsOnly == taxIdDigitsOnly;

    @override
    int get hashCode =>
        clientTerms.hashCode +
        centerTypes.hashCode +
        taxRegimes.hashCode +
        taxIdName.hashCode +
        taxIdDigitsOnly.hashCode;

  factory BusinessDataOptions.fromJson(Map<String, dynamic> json) => _$BusinessDataOptionsFromJson(json);

  Map<String, dynamic> toJson() => _$BusinessDataOptionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

