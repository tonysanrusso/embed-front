//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/refund_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_refund_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleRefundRequest {
  /// Returns a new [SaleRefundRequest] instance.
  SaleRefundRequest({

    required  this.lineIds,

    required  this.reason,

     this.refund,
  });

      /// Las lineas de la venta que se devuelven, enteras
  @JsonKey(
    
    name: r'lineIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> lineIds;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;



  @JsonKey(
    
    name: r'refund',
    required: false,
    includeIfNull: false,
  )


  final RefundRequest? refund;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleRefundRequest &&
      other.lineIds == lineIds &&
      other.reason == reason &&
      other.refund == refund;

    @override
    int get hashCode =>
        lineIds.hashCode +
        reason.hashCode +
        refund.hashCode;

  factory SaleRefundRequest.fromJson(Map<String, dynamic> json) => _$SaleRefundRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaleRefundRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

