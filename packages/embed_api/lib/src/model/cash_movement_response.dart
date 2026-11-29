//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/cash_movement_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cash_movement_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashMovementResponse {
  /// Returns a new [CashMovementResponse] instance.
  CashMovementResponse({

    required  this.id,

    required  this.type,

    required  this.amount,

    required  this.reason,

    required  this.recordedBy,

    required  this.occurredAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final CashMovementType type;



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



  @JsonKey(
    
    name: r'recordedBy',
    required: true,
    includeIfNull: false,
  )


  final String recordedBy;



  @JsonKey(
    
    name: r'occurredAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime occurredAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashMovementResponse &&
      other.id == id &&
      other.type == type &&
      other.amount == amount &&
      other.reason == reason &&
      other.recordedBy == recordedBy &&
      other.occurredAt == occurredAt;

    @override
    int get hashCode =>
        id.hashCode +
        type.hashCode +
        amount.hashCode +
        reason.hashCode +
        recordedBy.hashCode +
        occurredAt.hashCode;

  factory CashMovementResponse.fromJson(Map<String, dynamic> json) => _$CashMovementResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CashMovementResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

