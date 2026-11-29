//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'ticket_delivery_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TicketDeliveryRequest {
  /// Returns a new [TicketDeliveryRequest] instance.
  TicketDeliveryRequest({

     this.email,
  });

      /// A donde se envia. Sin el, al email de la ficha de la clienta.
  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TicketDeliveryRequest &&
      other.email == email;

    @override
    int get hashCode =>
        email.hashCode;

  factory TicketDeliveryRequest.fromJson(Map<String, dynamic> json) => _$TicketDeliveryRequestFromJson(json);

  Map<String, dynamic> toJson() => _$TicketDeliveryRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

