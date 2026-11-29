//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/sale_line_response.dart';
import 'package:embed_api/src/model/sale_client.dart';
import 'package:embed_api/src/model/discount.dart';
import 'package:embed_api/src/model/fiscal_document_response.dart';
import 'package:embed_api/src/model/sale_status.dart';
import 'package:embed_api/src/model/sale_payment_response.dart';
import 'package:embed_api/src/model/sale_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleResponse {
  /// Returns a new [SaleResponse] instance.
  SaleResponse({

    required  this.id,

    required  this.kind,

    required  this.status,

     this.number,

    required  this.currency,

     this.client,

     this.appointmentId,

    required  this.cashSessionId,

    required  this.lines,

     this.discount,

    required  this.discountTotal,

    required  this.discountPercent,

     this.discountApprovedBy,

    required  this.needsApproval,

    required  this.taxBase,

    required  this.taxAmount,

    required  this.total,

    required  this.depositApplied,

    required  this.creditApplied,

    required  this.balanceDue,

    required  this.availableCredit,

    required  this.changeGiven,

     this.notes,

     this.soldBy,

     this.soldAt,

     this.voidedBy,

     this.voidedAt,

     this.voidReason,

    required  this.payments,

    required  this.documents,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final SaleKind kind;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final SaleStatus status;



      /// Numero de ticket, correlativo en el centro. Falta mientras no se cobra.
  @JsonKey(
    
    name: r'number',
    required: false,
    includeIfNull: false,
  )


  final int? number;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



      /// Falta en una venta de paso, sin ficha
  @JsonKey(
    
    name: r'client',
    required: false,
    includeIfNull: false,
  )


  final SaleClient? client;



  @JsonKey(
    
    name: r'appointmentId',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentId;



  @JsonKey(
    
    name: r'cashSessionId',
    required: true,
    includeIfNull: false,
  )


  final String cashSessionId;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<SaleLineResponse> lines;



      /// Descuento sobre el total, si lo hay
  @JsonKey(
    
    name: r'discount',
    required: false,
    includeIfNull: false,
  )


  final Discount? discount;



      /// Todo lo descontado, en las lineas y sobre el total
  @JsonKey(
    
    name: r'discountTotal',
    required: true,
    includeIfNull: false,
  )


  final num discountTotal;



      /// Que parte del importe se descuenta, en porcentaje
  @JsonKey(
    
    name: r'discountPercent',
    required: true,
    includeIfNull: false,
  )


  final num discountPercent;



      /// Administrador que aprobo un descuento por encima del limite del centro
  @JsonKey(
    
    name: r'discountApprovedBy',
    required: false,
    includeIfNull: false,
  )


  final String? discountApprovedBy;



      /// El descuento supera el limite del centro y aun no lo ha aprobado un administrador. Asi la venta no se puede cobrar. 
  @JsonKey(
    
    name: r'needsApproval',
    required: true,
    includeIfNull: false,
  )


  final bool needsApproval;



  @JsonKey(
    
    name: r'taxBase',
    required: true,
    includeIfNull: false,
  )


  final num taxBase;



  @JsonKey(
    
    name: r'taxAmount',
    required: true,
    includeIfNull: false,
  )


  final num taxAmount;



      /// Lo que la clienta paga por la venta, con impuestos y descuentos
  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final num total;



      /// Adelanto ya cobrado, que se descuenta solo
  @JsonKey(
    
    name: r'depositApplied',
    required: true,
    includeIfNull: false,
  )


  final num depositApplied;



      /// Saldo a favor que se usa en esta venta
  @JsonKey(
    
    name: r'creditApplied',
    required: true,
    includeIfNull: false,
  )


  final num creditApplied;



      /// Lo que queda por cobrar. Es lo que tienen que sumar los pagos.
  @JsonKey(
    
    name: r'balanceDue',
    required: true,
    includeIfNull: false,
  )


  final num balanceDue;



      /// Saldo a favor de la clienta
  @JsonKey(
    
    name: r'availableCredit',
    required: true,
    includeIfNull: false,
  )


  final num availableCredit;



      /// El vuelto entregado
  @JsonKey(
    
    name: r'changeGiven',
    required: true,
    includeIfNull: false,
  )


  final num changeGiven;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



  @JsonKey(
    
    name: r'soldBy',
    required: false,
    includeIfNull: false,
  )


  final String? soldBy;



  @JsonKey(
    
    name: r'soldAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? soldAt;



  @JsonKey(
    
    name: r'voidedBy',
    required: false,
    includeIfNull: false,
  )


  final String? voidedBy;



  @JsonKey(
    
    name: r'voidedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? voidedAt;



  @JsonKey(
    
    name: r'voidReason',
    required: false,
    includeIfNull: false,
  )


  final String? voidReason;



  @JsonKey(
    
    name: r'payments',
    required: true,
    includeIfNull: false,
  )


  final List<SalePaymentResponse> payments;



  @JsonKey(
    
    name: r'documents',
    required: true,
    includeIfNull: false,
  )


  final List<FiscalDocumentResponse> documents;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleResponse &&
      other.id == id &&
      other.kind == kind &&
      other.status == status &&
      other.number == number &&
      other.currency == currency &&
      other.client == client &&
      other.appointmentId == appointmentId &&
      other.cashSessionId == cashSessionId &&
      other.lines == lines &&
      other.discount == discount &&
      other.discountTotal == discountTotal &&
      other.discountPercent == discountPercent &&
      other.discountApprovedBy == discountApprovedBy &&
      other.needsApproval == needsApproval &&
      other.taxBase == taxBase &&
      other.taxAmount == taxAmount &&
      other.total == total &&
      other.depositApplied == depositApplied &&
      other.creditApplied == creditApplied &&
      other.balanceDue == balanceDue &&
      other.availableCredit == availableCredit &&
      other.changeGiven == changeGiven &&
      other.notes == notes &&
      other.soldBy == soldBy &&
      other.soldAt == soldAt &&
      other.voidedBy == voidedBy &&
      other.voidedAt == voidedAt &&
      other.voidReason == voidReason &&
      other.payments == payments &&
      other.documents == documents;

    @override
    int get hashCode =>
        id.hashCode +
        kind.hashCode +
        status.hashCode +
        number.hashCode +
        currency.hashCode +
        client.hashCode +
        appointmentId.hashCode +
        cashSessionId.hashCode +
        lines.hashCode +
        discount.hashCode +
        discountTotal.hashCode +
        discountPercent.hashCode +
        discountApprovedBy.hashCode +
        needsApproval.hashCode +
        taxBase.hashCode +
        taxAmount.hashCode +
        total.hashCode +
        depositApplied.hashCode +
        creditApplied.hashCode +
        balanceDue.hashCode +
        availableCredit.hashCode +
        changeGiven.hashCode +
        notes.hashCode +
        soldBy.hashCode +
        soldAt.hashCode +
        voidedBy.hashCode +
        voidedAt.hashCode +
        voidReason.hashCode +
        payments.hashCode +
        documents.hashCode;

  factory SaleResponse.fromJson(Map<String, dynamic> json) => _$SaleResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SaleResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

