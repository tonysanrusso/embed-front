//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'ticket_whatsapp_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TicketWhatsappRequest {
  /// Returns a new [TicketWhatsappRequest] instance.
  TicketWhatsappRequest({

     this.phone,
  });

      /// A que numero va, con el prefijo del pais. Sin el, al de la ficha de la clienta.
  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TicketWhatsappRequest &&
      other.phone == phone;

    @override
    int get hashCode =>
        phone.hashCode;

  factory TicketWhatsappRequest.fromJson(Map<String, dynamic> json) => _$TicketWhatsappRequestFromJson(json);

  Map<String, dynamic> toJson() => _$TicketWhatsappRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

