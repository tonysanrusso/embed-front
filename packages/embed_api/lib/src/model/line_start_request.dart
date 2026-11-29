//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'line_start_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LineStartRequest {
  /// Returns a new [LineStartRequest] instance.
  LineStartRequest({

     this.alertsAcknowledged = false,

     this.pin,
  });

      /// Quien lo inicia confirma que las alertas de la clienta se han tenido en cuenta: la profesional las ha revisado, o recepcion la ha avisado. Queda en el historial de la cita, con quien y cuando. 
  @JsonKey(
    defaultValue: false,
    name: r'alertsAcknowledged',
    required: false,
    includeIfNull: false,
  )


  final bool? alertsAcknowledged;



      /// PIN de la profesional que lo inicia. Equivale a su firma en el consentimiento.
  @JsonKey(
    
    name: r'pin',
    required: false,
    includeIfNull: false,
  )


  final String? pin;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LineStartRequest &&
      other.alertsAcknowledged == alertsAcknowledged &&
      other.pin == pin;

    @override
    int get hashCode =>
        alertsAcknowledged.hashCode +
        pin.hashCode;

  factory LineStartRequest.fromJson(Map<String, dynamic> json) => _$LineStartRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LineStartRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

