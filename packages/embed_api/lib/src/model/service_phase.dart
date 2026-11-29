//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/phase_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'service_phase.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ServicePhase {
  /// Returns a new [ServicePhase] instance.
  ServicePhase({

    required  this.type,

    required  this.durationMinutes,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final PhaseType type;



          // minimum: 1
          // maximum: 1440
  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ServicePhase &&
      other.type == type &&
      other.durationMinutes == durationMinutes;

    @override
    int get hashCode =>
        type.hashCode +
        durationMinutes.hashCode;

  factory ServicePhase.fromJson(Map<String, dynamic> json) => _$ServicePhaseFromJson(json);

  Map<String, dynamic> toJson() => _$ServicePhaseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

