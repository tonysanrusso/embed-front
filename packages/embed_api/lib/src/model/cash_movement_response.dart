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

     this.recordedByName,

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



      /// Quien lo anoto. Falta si ya no esta entre el personal.
  @JsonKey(
    
    name: r'recordedByName',
    required: false,
    includeIfNull: false,
  )


  final String? recordedByName;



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
      other.recordedByName == recordedByName &&
      other.occurredAt == occurredAt;

    @override
    int get hashCode =>
        id.hashCode +
        type.hashCode +
        amount.hashCode +
        reason.hashCode +
        recordedBy.hashCode +
        recordedByName.hashCode +
        occurredAt.hashCode;

  factory CashMovementResponse.fromJson(Map<String, dynamic> json) => _$CashMovementResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CashMovementResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

