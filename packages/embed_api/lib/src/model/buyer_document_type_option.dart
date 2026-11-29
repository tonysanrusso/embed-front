//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'buyer_document_type_option.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BuyerDocumentTypeOption {
  /// Returns a new [BuyerDocumentTypeOption] instance.
  BuyerDocumentTypeOption({

    required  this.code,

    required  this.name,

    required  this.company,

    required  this.digitsOnly,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Es de contribuyente (en Peru, el RUC), no de persona
  @JsonKey(
    
    name: r'company',
    required: true,
    includeIfNull: false,
  )


  final bool company;



      /// Su numero se escribe solo con cifras, y la app puede ofrecer el teclado numerico
  @JsonKey(
    
    name: r'digitsOnly',
    required: true,
    includeIfNull: false,
  )


  final bool digitsOnly;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BuyerDocumentTypeOption &&
      other.code == code &&
      other.name == name &&
      other.company == company &&
      other.digitsOnly == digitsOnly;

    @override
    int get hashCode =>
        code.hashCode +
        name.hashCode +
        company.hashCode +
        digitsOnly.hashCode;

  factory BuyerDocumentTypeOption.fromJson(Map<String, dynamic> json) => _$BuyerDocumentTypeOptionFromJson(json);

  Map<String, dynamic> toJson() => _$BuyerDocumentTypeOptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

