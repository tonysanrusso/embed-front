//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/sale_document_type_option.dart';
import 'package:embed_api/src/model/buyer_document_type_option.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_document_options_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleDocumentOptionsResponse {
  /// Returns a new [SaleDocumentOptionsResponse] instance.
  SaleDocumentOptionsResponse({

    required  this.documentTypes,

    required  this.buyerDocumentTypes,
  });

  @JsonKey(
    
    name: r'documentTypes',
    required: true,
    includeIfNull: false,
  )


  final List<SaleDocumentTypeOption> documentTypes;



  @JsonKey(
    
    name: r'buyerDocumentTypes',
    required: true,
    includeIfNull: false,
  )


  final List<BuyerDocumentTypeOption> buyerDocumentTypes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleDocumentOptionsResponse &&
      other.documentTypes == documentTypes &&
      other.buyerDocumentTypes == buyerDocumentTypes;

    @override
    int get hashCode =>
        documentTypes.hashCode +
        buyerDocumentTypes.hashCode;

  factory SaleDocumentOptionsResponse.fromJson(Map<String, dynamic> json) => _$SaleDocumentOptionsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SaleDocumentOptionsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

