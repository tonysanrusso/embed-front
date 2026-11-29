//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/deposit_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'deposit_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DepositResponse {
  /// Returns a new [DepositResponse] instance.
  DepositResponse({

    required  this.id,

    required  this.appointmentId,

    required  this.clientId,

    required  this.amount,

    required  this.currency,

    required  this.status,

    required  this.collectedSaleId,

     this.appliedSaleId,

     this.resolvedAt,

     this.resolvedBy,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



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



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final DepositStatus status;



  @JsonKey(
    
    name: r'collectedSaleId',
    required: true,
    includeIfNull: false,
  )


  final String collectedSaleId;



  @JsonKey(
    
    name: r'appliedSaleId',
    required: false,
    includeIfNull: false,
  )


  final String? appliedSaleId;



  @JsonKey(
    
    name: r'resolvedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? resolvedAt;



  @JsonKey(
    
    name: r'resolvedBy',
    required: false,
    includeIfNull: false,
  )


  final String? resolvedBy;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DepositResponse &&
      other.id == id &&
      other.appointmentId == appointmentId &&
      other.clientId == clientId &&
      other.amount == amount &&
      other.currency == currency &&
      other.status == status &&
      other.collectedSaleId == collectedSaleId &&
      other.appliedSaleId == appliedSaleId &&
      other.resolvedAt == resolvedAt &&
      other.resolvedBy == resolvedBy;

    @override
    int get hashCode =>
        id.hashCode +
        appointmentId.hashCode +
        clientId.hashCode +
        amount.hashCode +
        currency.hashCode +
        status.hashCode +
        collectedSaleId.hashCode +
        appliedSaleId.hashCode +
        resolvedAt.hashCode +
        resolvedBy.hashCode;

  factory DepositResponse.fromJson(Map<String, dynamic> json) => _$DepositResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DepositResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

