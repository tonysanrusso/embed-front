//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'reminder_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReminderResponse {
  /// Returns a new [ReminderResponse] instance.
  ReminderResponse({

    required  this.appointmentId,

    required  this.clientId,

    required  this.clientName,

    required  this.phone,

    required  this.startsAt,

    required  this.services,

    required  this.confirmed,

    required  this.body,

    required  this.whatsappUrl,

    required  this.sent,

     this.sentAt,

     this.sentBy,
  });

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
    
    name: r'clientName',
    required: true,
    includeIfNull: false,
  )


  final String clientName;



      /// Con el prefijo del pais, para que el enlace de WhatsApp funcione
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



  @JsonKey(
    
    name: r'services',
    required: true,
    includeIfNull: false,
  )


  final List<String> services;



      /// La clienta ya ha confirmado que viene
  @JsonKey(
    
    name: r'confirmed',
    required: true,
    includeIfNull: false,
  )


  final bool confirmed;



      /// El mensaje ya escrito. Es uno para todas las citas de la clienta ese dia.
  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



      /// Enlace que abre WhatsApp con el numero de la clienta y el mensaje ya escrito
  @JsonKey(
    
    name: r'whatsappUrl',
    required: true,
    includeIfNull: false,
  )


  final String whatsappUrl;



  @JsonKey(
    
    name: r'sent',
    required: true,
    includeIfNull: false,
  )


  final bool sent;



  @JsonKey(
    
    name: r'sentAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? sentAt;



  @JsonKey(
    
    name: r'sentBy',
    required: false,
    includeIfNull: false,
  )


  final String? sentBy;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ReminderResponse &&
      other.appointmentId == appointmentId &&
      other.clientId == clientId &&
      other.clientName == clientName &&
      other.phone == phone &&
      other.startsAt == startsAt &&
      other.services == services &&
      other.confirmed == confirmed &&
      other.body == body &&
      other.whatsappUrl == whatsappUrl &&
      other.sent == sent &&
      other.sentAt == sentAt &&
      other.sentBy == sentBy;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        clientId.hashCode +
        clientName.hashCode +
        phone.hashCode +
        startsAt.hashCode +
        services.hashCode +
        confirmed.hashCode +
        body.hashCode +
        whatsappUrl.hashCode +
        sent.hashCode +
        sentAt.hashCode +
        sentBy.hashCode;

  factory ReminderResponse.fromJson(Map<String, dynamic> json) => _$ReminderResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ReminderResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

