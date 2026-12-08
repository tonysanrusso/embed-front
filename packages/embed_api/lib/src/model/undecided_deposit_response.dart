//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/deposit_response.dart';
import 'package:embed_api/src/model/deposit_appointment_ending.dart';
import 'package:json_annotation/json_annotation.dart';

part 'undecided_deposit_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UndecidedDepositResponse {
  /// Returns a new [UndecidedDepositResponse] instance.
  UndecidedDepositResponse({

    required  this.deposit,

    required  this.clientName,

    required  this.appointmentStartsAt,

    required  this.appointmentEnding,
  });

  @JsonKey(
    
    name: r'deposit',
    required: true,
    includeIfNull: false,
  )


  final DepositResponse deposit;



  @JsonKey(
    
    name: r'clientName',
    required: true,
    includeIfNull: false,
  )


  final String clientName;



      /// Cuando era la cita
  @JsonKey(
    
    name: r'appointmentStartsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime appointmentStartsAt;



  @JsonKey(
    
    name: r'appointmentEnding',
    required: true,
    includeIfNull: false,
  )


  final DepositAppointmentEnding appointmentEnding;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UndecidedDepositResponse &&
      other.deposit == deposit &&
      other.clientName == clientName &&
      other.appointmentStartsAt == appointmentStartsAt &&
      other.appointmentEnding == appointmentEnding;

    @override
    int get hashCode =>
        deposit.hashCode +
        clientName.hashCode +
        appointmentStartsAt.hashCode +
        appointmentEnding.hashCode;

  factory UndecidedDepositResponse.fromJson(Map<String, dynamic> json) => _$UndecidedDepositResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UndecidedDepositResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

