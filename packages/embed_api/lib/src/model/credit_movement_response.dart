//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/credit_origin.dart';
import 'package:json_annotation/json_annotation.dart';

part 'credit_movement_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreditMovementResponse {
  /// Returns a new [CreditMovementResponse] instance.
  CreditMovementResponse({

    required  this.id,

    required  this.origin,

    required  this.amount,

     this.depositId,

     this.saleId,

     this.expiresOn,

     this.note,

     this.recordedBy,

    required  this.occurredAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'origin',
    required: true,
    includeIfNull: false,
  )


  final CreditOrigin origin;



      /// Positivo si entra en el saldo, negativo si sale
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final num amount;



  @JsonKey(
    
    name: r'depositId',
    required: false,
    includeIfNull: false,
  )


  final String? depositId;



      /// Venta en la que se usa, o de la que sale
  @JsonKey(
    
    name: r'saleId',
    required: false,
    includeIfNull: false,
  )


  final String? saleId;



  @JsonKey(
    
    name: r'expiresOn',
    required: false,
    includeIfNull: false,
  )


  final String? expiresOn;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: false,
  )


  final String? note;



  @JsonKey(
    
    name: r'recordedBy',
    required: false,
    includeIfNull: false,
  )


  final String? recordedBy;



  @JsonKey(
    
    name: r'occurredAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime occurredAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreditMovementResponse &&
      other.id == id &&
      other.origin == origin &&
      other.amount == amount &&
      other.depositId == depositId &&
      other.saleId == saleId &&
      other.expiresOn == expiresOn &&
      other.note == note &&
      other.recordedBy == recordedBy &&
      other.occurredAt == occurredAt;

    @override
    int get hashCode =>
        id.hashCode +
        origin.hashCode +
        amount.hashCode +
        depositId.hashCode +
        saleId.hashCode +
        expiresOn.hashCode +
        note.hashCode +
        recordedBy.hashCode +
        occurredAt.hashCode;

  factory CreditMovementResponse.fromJson(Map<String, dynamic> json) => _$CreditMovementResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreditMovementResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

