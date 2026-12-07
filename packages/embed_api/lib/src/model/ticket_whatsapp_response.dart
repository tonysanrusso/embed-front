//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'ticket_whatsapp_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TicketWhatsappResponse {
  /// Returns a new [TicketWhatsappResponse] instance.
  TicketWhatsappResponse({

    required  this.body,

    required  this.whatsappUrl,
  });

      /// El mensaje ya escrito, con el enlace que abre el ticket
  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



      /// Abre WhatsApp con el numero y el mensaje
  @JsonKey(
    
    name: r'whatsappUrl',
    required: true,
    includeIfNull: false,
  )


  final String whatsappUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TicketWhatsappResponse &&
      other.body == body &&
      other.whatsappUrl == whatsappUrl;

    @override
    int get hashCode =>
        body.hashCode +
        whatsappUrl.hashCode;

  factory TicketWhatsappResponse.fromJson(Map<String, dynamic> json) => _$TicketWhatsappResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TicketWhatsappResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

