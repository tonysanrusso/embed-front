//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/schedule_pattern_day.dart';
import 'package:json_annotation/json_annotation.dart';

part 'schedule_pattern_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SchedulePatternRequest {
  /// Returns a new [SchedulePatternRequest] instance.
  SchedulePatternRequest({

     this.followsCenter = false,

    required  this.cycleWeeks,

    required  this.validFrom,

    required  this.days,
  });

      /// Trabaja las horas a las que abre la sede cada dia. Entonces `days` va vacio y `cycleWeeks` es 1. Es el patron que recibe sola quien empieza a atender. 
  @JsonKey(
    defaultValue: false,
    name: r'followsCenter',
    required: false,
    includeIfNull: false,
  )


  final bool? followsCenter;



      /// 1 para un horario fijo; 2 o mas para rotaciones
          // minimum: 1
          // maximum: 12
  @JsonKey(
    
    name: r'cycleWeeks',
    required: true,
    includeIfNull: false,
  )


  final int cycleWeeks;



      /// Primer dia en que rige
  @JsonKey(
    
    name: r'validFrom',
    required: true,
    includeIfNull: false,
  )


  final String validFrom;



  @JsonKey(
    
    name: r'days',
    required: true,
    includeIfNull: false,
  )


  final List<SchedulePatternDay> days;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SchedulePatternRequest &&
      other.followsCenter == followsCenter &&
      other.cycleWeeks == cycleWeeks &&
      other.validFrom == validFrom &&
      other.days == days;

    @override
    int get hashCode =>
        followsCenter.hashCode +
        cycleWeeks.hashCode +
        validFrom.hashCode +
        days.hashCode;

  factory SchedulePatternRequest.fromJson(Map<String, dynamic> json) => _$SchedulePatternRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SchedulePatternRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

