//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_origin.dart';
import 'package:embed_api/src/model/appointment_warning.dart';
import 'package:embed_api/src/model/appointment_line_response.dart';
import 'package:embed_api/src/model/visit_status.dart';
import 'package:embed_api/src/model/appointment_payment_status.dart';
import 'package:embed_api/src/model/appointment_client.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentResponse {
  /// Returns a new [AppointmentResponse] instance.
  AppointmentResponse({

    required  this.id,

    required  this.branchId,

     this.client,

    required  this.origin,

    required  this.visitStatus,

    required  this.paymentStatus,

    required  this.startsAt,

    required  this.endsAt,

    required  this.currency,

    required  this.totalAmount,

    required  this.depositRequired,

     this.depositDueAt,

     this.notes,

     this.cancellationReason,

    required  this.lines,

     this.warnings,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



      /// Falta si es una clienta de paso
  @JsonKey(
    
    name: r'client',
    required: false,
    includeIfNull: false,
  )


  final AppointmentClient? client;



  @JsonKey(
    
    name: r'origin',
    required: true,
    includeIfNull: false,
  )


  final AppointmentOrigin origin;



  @JsonKey(
    
    name: r'visitStatus',
    required: true,
    includeIfNull: false,
  )


  final VisitStatus visitStatus;



  @JsonKey(
    
    name: r'paymentStatus',
    required: true,
    includeIfNull: false,
  )


  final AppointmentPaymentStatus paymentStatus;



      /// Inicio del primer servicio
  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



      /// Fin del ultimo servicio, sin la limpieza
  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'totalAmount',
    required: true,
    includeIfNull: false,
  )


  final num totalAmount;



      /// Adelanto exigido. Cero si no se pide.
  @JsonKey(
    
    name: r'depositRequired',
    required: true,
    includeIfNull: false,
  )


  final num depositRequired;



      /// Hasta cuando se guarda el hueco sin pagar el adelanto
  @JsonKey(
    
    name: r'depositDueAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? depositDueAt;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



  @JsonKey(
    
    name: r'cancellationReason',
    required: false,
    includeIfNull: false,
  )


  final String? cancellationReason;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<AppointmentLineResponse> lines;



      /// Avisos que no han impedido guardar la cita. Solo vienen en la respuesta de reservarla o cambiarla. 
  @JsonKey(
    
    name: r'warnings',
    required: false,
    includeIfNull: false,
  )


  final List<AppointmentWarning>? warnings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentResponse &&
      other.id == id &&
      other.branchId == branchId &&
      other.client == client &&
      other.origin == origin &&
      other.visitStatus == visitStatus &&
      other.paymentStatus == paymentStatus &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.currency == currency &&
      other.totalAmount == totalAmount &&
      other.depositRequired == depositRequired &&
      other.depositDueAt == depositDueAt &&
      other.notes == notes &&
      other.cancellationReason == cancellationReason &&
      other.lines == lines &&
      other.warnings == warnings;

    @override
    int get hashCode =>
        id.hashCode +
        branchId.hashCode +
        client.hashCode +
        origin.hashCode +
        visitStatus.hashCode +
        paymentStatus.hashCode +
        startsAt.hashCode +
        endsAt.hashCode +
        currency.hashCode +
        totalAmount.hashCode +
        depositRequired.hashCode +
        depositDueAt.hashCode +
        notes.hashCode +
        cancellationReason.hashCode +
        lines.hashCode +
        warnings.hashCode;

  factory AppointmentResponse.fromJson(Map<String, dynamic> json) => _$AppointmentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

