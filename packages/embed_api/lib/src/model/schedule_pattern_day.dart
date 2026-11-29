//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'schedule_pattern_day.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SchedulePatternDay {
  /// Returns a new [SchedulePatternDay] instance.
  SchedulePatternDay({

    required  this.weekIndex,

    required  this.dayOfWeek,

    required  this.shiftTemplateId,
  });

      /// Semana del ciclo, de 1 a cycleWeeks
          // minimum: 1
          // maximum: 12
  @JsonKey(
    
    name: r'weekIndex',
    required: true,
    includeIfNull: false,
  )


  final int weekIndex;



          // minimum: 1
          // maximum: 7
  @JsonKey(
    
    name: r'dayOfWeek',
    required: true,
    includeIfNull: false,
  )


  final int dayOfWeek;



  @JsonKey(
    
    name: r'shiftTemplateId',
    required: true,
    includeIfNull: false,
  )


  final String shiftTemplateId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SchedulePatternDay &&
      other.weekIndex == weekIndex &&
      other.dayOfWeek == dayOfWeek &&
      other.shiftTemplateId == shiftTemplateId;

    @override
    int get hashCode =>
        weekIndex.hashCode +
        dayOfWeek.hashCode +
        shiftTemplateId.hashCode;

  factory SchedulePatternDay.fromJson(Map<String, dynamic> json) => _$SchedulePatternDayFromJson(json);

  Map<String, dynamic> toJson() => _$SchedulePatternDayToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

