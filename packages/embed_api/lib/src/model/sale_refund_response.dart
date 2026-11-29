//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/sale_refund_line_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_refund_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleRefundResponse {
  /// Returns a new [SaleRefundResponse] instance.
  SaleRefundResponse({

    required  this.id,

    required  this.saleId,

    required  this.amount,

    required  this.currency,

    required  this.moneyRefunded,

    required  this.creditAdded,

    required  this.reason,

    required  this.refundedBy,

    required  this.refundedAt,

    required  this.lines,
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
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final num amount;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



      /// Lo devuelto en dinero
  @JsonKey(
    
    name: r'moneyRefunded',
    required: true,
    includeIfNull: false,
  )


  final num moneyRefunded;



      /// Lo que paso a saldo a favor de la clienta
  @JsonKey(
    
    name: r'creditAdded',
    required: true,
    includeIfNull: false,
  )


  final num creditAdded;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;



  @JsonKey(
    
    name: r'refundedBy',
    required: true,
    includeIfNull: false,
  )


  final String refundedBy;



  @JsonKey(
    
    name: r'refundedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime refundedAt;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<SaleRefundLineResponse> lines;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleRefundResponse &&
      other.id == id &&
      other.saleId == saleId &&
      other.amount == amount &&
      other.currency == currency &&
      other.moneyRefunded == moneyRefunded &&
      other.creditAdded == creditAdded &&
      other.reason == reason &&
      other.refundedBy == refundedBy &&
      other.refundedAt == refundedAt &&
      other.lines == lines;

    @override
    int get hashCode =>
        id.hashCode +
        saleId.hashCode +
        amount.hashCode +
        currency.hashCode +
        moneyRefunded.hashCode +
        creditAdded.hashCode +
        reason.hashCode +
        refundedBy.hashCode +
        refundedAt.hashCode +
        lines.hashCode;

  factory SaleRefundResponse.fromJson(Map<String, dynamic> json) => _$SaleRefundResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SaleRefundResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

