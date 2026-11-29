//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'pending_charge_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PendingChargeResponse {
  /// Returns a new [PendingChargeResponse] instance.
  PendingChargeResponse({

    required  this.appointmentId,

     this.clientId,

     this.clientName,

    required  this.startsAt,

    required  this.total,

    required  this.depositPaid,

    required  this.allFinished,

     this.openSaleId,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'clientId',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;



  @JsonKey(
    
    name: r'clientName',
    required: false,
    includeIfNull: false,
  )


  final String? clientName;



  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final num total;



      /// Adelanto ya cobrado, que se descontara
  @JsonKey(
    
    name: r'depositPaid',
    required: true,
    includeIfNull: false,
  )


  final num depositPaid;



      /// Todos sus servicios estan finalizados - se destaca en la lista
  @JsonKey(
    
    name: r'allFinished',
    required: true,
    includeIfNull: false,
  )


  final bool allFinished;



      /// La venta que ya se le esta preparando, si la hay
  @JsonKey(
    
    name: r'openSaleId',
    required: false,
    includeIfNull: false,
  )


  final String? openSaleId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PendingChargeResponse &&
      other.appointmentId == appointmentId &&
      other.clientId == clientId &&
      other.clientName == clientName &&
      other.startsAt == startsAt &&
      other.total == total &&
      other.depositPaid == depositPaid &&
      other.allFinished == allFinished &&
      other.openSaleId == openSaleId;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        clientId.hashCode +
        clientName.hashCode +
        startsAt.hashCode +
        total.hashCode +
        depositPaid.hashCode +
        allFinished.hashCode +
        openSaleId.hashCode;

  factory PendingChargeResponse.fromJson(Map<String, dynamic> json) => _$PendingChargeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PendingChargeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

