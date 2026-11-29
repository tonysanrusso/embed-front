//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_visit_service.dart';
import 'package:embed_api/src/model/client_visit_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_visit_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientVisitResponse {
  /// Returns a new [ClientVisitResponse] instance.
  ClientVisitResponse({

    required  this.appointmentId,

    required  this.startsAt,

    required  this.endsAt,

    required  this.status,

    required  this.totalAmount,

    required  this.currency,

    required  this.services,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final ClientVisitStatus status;



  @JsonKey(
    
    name: r'totalAmount',
    required: true,
    includeIfNull: false,
  )


  final num totalAmount;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'services',
    required: true,
    includeIfNull: false,
  )


  final List<ClientVisitService> services;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientVisitResponse &&
      other.appointmentId == appointmentId &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.status == status &&
      other.totalAmount == totalAmount &&
      other.currency == currency &&
      other.services == services;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        startsAt.hashCode +
        endsAt.hashCode +
        status.hashCode +
        totalAmount.hashCode +
        currency.hashCode +
        services.hashCode;

  factory ClientVisitResponse.fromJson(Map<String, dynamic> json) => _$ClientVisitResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientVisitResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

