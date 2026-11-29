//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/refund_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_void_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleVoidRequest {
  /// Returns a new [SaleVoidRequest] instance.
  SaleVoidRequest({

    required  this.reason,

     this.refund,
  });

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
    bool operator ==(Object other) => identical(this, other) || other is SaleVoidRequest &&
      other.reason == reason &&
      other.refund == refund;

    @override
    int get hashCode =>
        reason.hashCode +
        refund.hashCode;

  factory SaleVoidRequest.fromJson(Map<String, dynamic> json) => _$SaleVoidRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaleVoidRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

