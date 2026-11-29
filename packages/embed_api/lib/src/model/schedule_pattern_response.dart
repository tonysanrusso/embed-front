//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/schedule_pattern_day.dart';
import 'package:json_annotation/json_annotation.dart';

part 'schedule_pattern_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SchedulePatternResponse {
  /// Returns a new [SchedulePatternResponse] instance.
  SchedulePatternResponse({

    required  this.followsCenter,

    required  this.id,

    required  this.employeeId,

    required  this.cycleWeeks,

    required  this.validFrom,

     this.validTo,

    required  this.days,
  });

      /// Trabaja cuando abre el centro; no lleva turnos.
  @JsonKey(
    
    name: r'followsCenter',
    required: true,
    includeIfNull: false,
  )


  final bool followsCenter;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'employeeId',
    required: true,
    includeIfNull: false,
  )


  final String employeeId;



  @JsonKey(
    
    name: r'cycleWeeks',
    required: true,
    includeIfNull: false,
  )


  final int cycleWeeks;



  @JsonKey(
    
    name: r'validFrom',
    required: true,
    includeIfNull: false,
  )


  final String validFrom;



      /// Ultimo dia en que rigio. Ausente en el patron vigente.
  @JsonKey(
    
    name: r'validTo',
    required: false,
    includeIfNull: false,
  )


  final String? validTo;



  @JsonKey(
    
    name: r'days',
    required: true,
    includeIfNull: false,
  )


  final List<SchedulePatternDay> days;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SchedulePatternResponse &&
      other.followsCenter == followsCenter &&
      other.id == id &&
      other.employeeId == employeeId &&
      other.cycleWeeks == cycleWeeks &&
      other.validFrom == validFrom &&
      other.validTo == validTo &&
      other.days == days;

    @override
    int get hashCode =>
        followsCenter.hashCode +
        id.hashCode +
        employeeId.hashCode +
        cycleWeeks.hashCode +
        validFrom.hashCode +
        validTo.hashCode +
        days.hashCode;

  factory SchedulePatternResponse.fromJson(Map<String, dynamic> json) => _$SchedulePatternResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SchedulePatternResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

