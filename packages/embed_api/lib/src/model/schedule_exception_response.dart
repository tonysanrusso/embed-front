//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/schedule_exception_type.dart';
import 'package:embed_api/src/model/time_range.dart';
import 'package:json_annotation/json_annotation.dart';

part 'schedule_exception_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ScheduleExceptionResponse {
  /// Returns a new [ScheduleExceptionResponse] instance.
  ScheduleExceptionResponse({

    required  this.id,

    required  this.employeeId,

    required  this.startsOn,

    required  this.endsOn,

    required  this.type,

     this.shiftTemplateId,

     this.extraHours,

     this.reason,
  });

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
    
    name: r'startsOn',
    required: true,
    includeIfNull: false,
  )


  final String startsOn;



  @JsonKey(
    
    name: r'endsOn',
    required: true,
    includeIfNull: false,
  )


  final String endsOn;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ScheduleExceptionType type;



  @JsonKey(
    
    name: r'shiftTemplateId',
    required: false,
    includeIfNull: false,
  )


  final String? shiftTemplateId;



  @JsonKey(
    
    name: r'extraHours',
    required: false,
    includeIfNull: false,
  )


  final TimeRange? extraHours;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ScheduleExceptionResponse &&
      other.id == id &&
      other.employeeId == employeeId &&
      other.startsOn == startsOn &&
      other.endsOn == endsOn &&
      other.type == type &&
      other.shiftTemplateId == shiftTemplateId &&
      other.extraHours == extraHours &&
      other.reason == reason;

    @override
    int get hashCode =>
        id.hashCode +
        employeeId.hashCode +
        startsOn.hashCode +
        endsOn.hashCode +
        type.hashCode +
        shiftTemplateId.hashCode +
        extraHours.hashCode +
        reason.hashCode;

  factory ScheduleExceptionResponse.fromJson(Map<String, dynamic> json) => _$ScheduleExceptionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleExceptionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

