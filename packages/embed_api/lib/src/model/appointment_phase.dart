//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/phase_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_phase.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentPhase {
  /// Returns a new [AppointmentPhase] instance.
  AppointmentPhase({

    required  this.type,

    required  this.startsAt,

    required  this.endsAt,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final PhaseType type;



  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentPhase &&
      other.type == type &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt;

    @override
    int get hashCode =>
        type.hashCode +
        startsAt.hashCode +
        endsAt.hashCode;

  factory AppointmentPhase.fromJson(Map<String, dynamic> json) => _$AppointmentPhaseFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentPhaseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

