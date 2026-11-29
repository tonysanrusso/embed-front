//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/fiscal_document_status.dart';
import 'package:embed_api/src/model/fiscal_document_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'fiscal_document_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FiscalDocumentResponse {
  /// Returns a new [FiscalDocumentResponse] instance.
  FiscalDocumentResponse({

    required  this.id,

    required  this.saleId,

    required  this.typeCode,

    required  this.typeName,

    required  this.kind,

    required  this.status,

     this.series,

     this.number,

     this.buyerDocumentType,

     this.buyerDocumentNumber,

     this.buyerName,

     this.buyerAddress,

    required  this.currency,

    required  this.total,

     this.creditedDocumentId,

     this.createdAt,

     this.issuedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'saleId',
    required: true,
    includeIfNull: false,
  )


  final String saleId;



  @JsonKey(
    
    name: r'typeCode',
    required: true,
    includeIfNull: false,
  )


  final String typeCode;



  @JsonKey(
    
    name: r'typeName',
    required: true,
    includeIfNull: false,
  )


  final String typeName;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final FiscalDocumentKind kind;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final FiscalDocumentStatus status;



  @JsonKey(
    
    name: r'series',
    required: false,
    includeIfNull: false,
  )


  final String? series;



  @JsonKey(
    
    name: r'number',
    required: false,
    includeIfNull: false,
  )


  final String? number;



      /// Codigo del tipo de documento del comprador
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



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final num total;



      /// En una nota de credito, el comprobante que anula
  @JsonKey(
    
    name: r'creditedDocumentId',
    required: false,
    includeIfNull: false,
  )


  final String? creditedDocumentId;



      /// Cuando nacio el comprobante, que es cuando se cobro la venta. Falta en la respuesta del propio cobro, donde acaba de nacer. 
  @JsonKey(
    
    name: r'createdAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? createdAt;



  @JsonKey(
    
    name: r'issuedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? issuedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is FiscalDocumentResponse &&
      other.id == id &&
      other.saleId == saleId &&
      other.typeCode == typeCode &&
      other.typeName == typeName &&
      other.kind == kind &&
      other.status == status &&
      other.series == series &&
      other.number == number &&
      other.buyerDocumentType == buyerDocumentType &&
      other.buyerDocumentNumber == buyerDocumentNumber &&
      other.buyerName == buyerName &&
      other.buyerAddress == buyerAddress &&
      other.currency == currency &&
      other.total == total &&
      other.creditedDocumentId == creditedDocumentId &&
      other.createdAt == createdAt &&
      other.issuedAt == issuedAt;

    @override
    int get hashCode =>
        id.hashCode +
        saleId.hashCode +
        typeCode.hashCode +
        typeName.hashCode +
        kind.hashCode +
        status.hashCode +
        series.hashCode +
        number.hashCode +
        buyerDocumentType.hashCode +
        buyerDocumentNumber.hashCode +
        buyerName.hashCode +
        buyerAddress.hashCode +
        currency.hashCode +
        total.hashCode +
        creditedDocumentId.hashCode +
        createdAt.hashCode +
        issuedAt.hashCode;

  factory FiscalDocumentResponse.fromJson(Map<String, dynamic> json) => _$FiscalDocumentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FiscalDocumentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

