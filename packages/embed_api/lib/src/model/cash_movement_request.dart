//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/cash_movement_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cash_movement_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashMovementRequest {
  /// Returns a new [CashMovementRequest] instance.
  CashMovementRequest({

    required  this.type,

    required  this.amount,

    required  this.reason,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final CashMovementType type;



          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final num amount;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashMovementRequest &&
      other.type == type &&
      other.amount == amount &&
      other.reason == reason;

    @override
    int get hashCode =>
        type.hashCode +
        amount.hashCode +
        reason.hashCode;

  factory CashMovementRequest.fromJson(Map<String, dynamic> json) => _$CashMovementRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CashMovementRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

