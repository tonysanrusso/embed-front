//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'ticket_delivery_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TicketDeliveryResponse {
  /// Returns a new [TicketDeliveryResponse] instance.
  TicketDeliveryResponse({

    required  this.recipient,

    required  this.sent,
  });

      /// El email al que se ha enviado
  @JsonKey(
    
    name: r'recipient',
    required: true,
    includeIfNull: false,
  )


  final String recipient;



      /// El email ha salido. Si no, queda apuntado el fallo y se puede reintentar.
  @JsonKey(
    
    name: r'sent',
    required: true,
    includeIfNull: false,
  )


  final bool sent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TicketDeliveryResponse &&
      other.recipient == recipient &&
      other.sent == sent;

    @override
    int get hashCode =>
        recipient.hashCode +
        sent.hashCode;

  factory TicketDeliveryResponse.fromJson(Map<String, dynamic> json) => _$TicketDeliveryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TicketDeliveryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

