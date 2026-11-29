//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/slot_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_slot_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentSlotResponse {
  /// Returns a new [AppointmentSlotResponse] instance.
  AppointmentSlotResponse({

    required  this.startsAt,

    required  this.endsAt,

    required  this.lines,
  });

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



      /// El hueco de cada servicio, en el orden en que se pidieron
  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<SlotResponse> lines;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentSlotResponse &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.lines == lines;

    @override
    int get hashCode =>
        startsAt.hashCode +
        endsAt.hashCode +
        lines.hashCode;

  factory AppointmentSlotResponse.fromJson(Map<String, dynamic> json) => _$AppointmentSlotResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentSlotResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

