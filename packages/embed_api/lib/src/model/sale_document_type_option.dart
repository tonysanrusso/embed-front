//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/fiscal_document_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_document_type_option.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleDocumentTypeOption {
  /// Returns a new [SaleDocumentTypeOption] instance.
  SaleDocumentTypeOption({

    required  this.code,

    required  this.name,

    required  this.kind,

    required  this.requiresBuyerTaxId,

     this.buyerIdRequiredAbove,

    required  this.preferred,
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



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final FiscalDocumentKind kind;



      /// Exige el documento de contribuyente y la razon social de quien compra
  @JsonKey(
    
    name: r'requiresBuyerTaxId',
    required: true,
    includeIfNull: false,
  )


  final bool requiresBuyerTaxId;



      /// Importe a partir del cual hay que identificar a quien compra con su documento. Falta si nunca.
  @JsonKey(
    
    name: r'buyerIdRequiredAbove',
    required: false,
    includeIfNull: false,
  )


  final num? buyerIdRequiredAbove;



      /// Es el que se da si no se elige otro
  @JsonKey(
    
    name: r'preferred',
    required: true,
    includeIfNull: false,
  )


  final bool preferred;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleDocumentTypeOption &&
      other.code == code &&
      other.name == name &&
      other.kind == kind &&
      other.requiresBuyerTaxId == requiresBuyerTaxId &&
      other.buyerIdRequiredAbove == buyerIdRequiredAbove &&
      other.preferred == preferred;

    @override
    int get hashCode =>
        code.hashCode +
        name.hashCode +
        kind.hashCode +
        requiresBuyerTaxId.hashCode +
        buyerIdRequiredAbove.hashCode +
        preferred.hashCode;

  factory SaleDocumentTypeOption.fromJson(Map<String, dynamic> json) => _$SaleDocumentTypeOptionFromJson(json);

  Map<String, dynamic> toJson() => _$SaleDocumentTypeOptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

