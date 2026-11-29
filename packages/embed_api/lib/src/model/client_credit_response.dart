//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/credit_movement_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_credit_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientCreditResponse {
  /// Returns a new [ClientCreditResponse] instance.
  ClientCreditResponse({

    required  this.clientId,

    required  this.balance,

    required  this.movements,
  });

  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'balance',
    required: true,
    includeIfNull: false,
  )


  final num balance;



      /// Del mas antiguo al mas reciente
  @JsonKey(
    
    name: r'movements',
    required: true,
    includeIfNull: false,
  )


  final List<CreditMovementResponse> movements;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientCreditResponse &&
      other.clientId == clientId &&
      other.balance == balance &&
      other.movements == movements;

    @override
    int get hashCode =>
        clientId.hashCode +
        balance.hashCode +
        movements.hashCode;

  factory ClientCreditResponse.fromJson(Map<String, dynamic> json) => _$ClientCreditResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientCreditResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

