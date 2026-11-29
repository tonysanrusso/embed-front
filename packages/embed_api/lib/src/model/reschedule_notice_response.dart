//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'reschedule_notice_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RescheduleNoticeResponse {
  /// Returns a new [RescheduleNoticeResponse] instance.
  RescheduleNoticeResponse({

    required  this.body,

    required  this.whatsappUrl,
  });

      /// El mensaje ya escrito, con el dia y la hora en los que ha quedado la cita
  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



      /// Abre WhatsApp con el numero de la clienta y el mensaje
  @JsonKey(
    
    name: r'whatsappUrl',
    required: true,
    includeIfNull: false,
  )


  final String whatsappUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RescheduleNoticeResponse &&
      other.body == body &&
      other.whatsappUrl == whatsappUrl;

    @override
    int get hashCode =>
        body.hashCode +
        whatsappUrl.hashCode;

  factory RescheduleNoticeResponse.fromJson(Map<String, dynamic> json) => _$RescheduleNoticeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RescheduleNoticeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

