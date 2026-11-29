//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'sale_document_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleDocumentRequest {
  /// Returns a new [SaleDocumentRequest] instance.
  SaleDocumentRequest({

     this.typeCode,

     this.buyerDocumentType,

     this.buyerDocumentNumber,

     this.buyerName,

     this.buyerAddress,
  });

      /// Codigo del comprobante. Sin el, el que el pais propone por defecto.
  @JsonKey(
    
    name: r'typeCode',
    required: false,
    includeIfNull: false,
  )


  final String? typeCode;



  @JsonKey(
    
    name: r'buyerDocumentType',
    required: false,
    includeIfNull: false,
  )


  final String? buyerDocumentType;



  @JsonKey(
    
    name: r'buyerDocumentNumber',
    required: false,
    includeIfNull: false,
  )


  final String? buyerDocumentNumber;



      /// Nombre o razon social
  @JsonKey(
    
    name: r'buyerName',
    required: false,
    includeIfNull: false,
  )


  final String? buyerName;



  @JsonKey(
    
    name: r'buyerAddress',
    required: false,
    includeIfNull: false,
  )


  final String? buyerAddress;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleDocumentRequest &&
      other.typeCode == typeCode &&
      other.buyerDocumentType == buyerDocumentType &&
      other.buyerDocumentNumber == buyerDocumentNumber &&
      other.buyerName == buyerName &&
      other.buyerAddress == buyerAddress;

    @override
    int get hashCode =>
        typeCode.hashCode +
        buyerDocumentType.hashCode +
        buyerDocumentNumber.hashCode +
        buyerName.hashCode +
        buyerAddress.hashCode;

  factory SaleDocumentRequest.fromJson(Map<String, dynamic> json) => _$SaleDocumentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaleDocumentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

