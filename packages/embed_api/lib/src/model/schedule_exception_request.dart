//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/schedule_exception_type.dart';
import 'package:embed_api/src/model/time_range.dart';
import 'package:json_annotation/json_annotation.dart';

part 'schedule_exception_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ScheduleExceptionRequest {
  /// Returns a new [ScheduleExceptionRequest] instance.
  ScheduleExceptionRequest({

    required  this.employeeId,

    required  this.startsOn,

    required  this.endsOn,

    required  this.type,

     this.shiftTemplateId,

     this.extraHours,

     this.reason,
  });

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



      /// Ultimo dia, incluido. Igual o posterior a startsOn.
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



      /// Solo, y siempre, en SHIFT_CHANGE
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
    bool operator ==(Object other) => identical(this, other) || other is ScheduleExceptionRequest &&
      other.employeeId == employeeId &&
      other.startsOn == startsOn &&
      other.endsOn == endsOn &&
      other.type == type &&
      other.shiftTemplateId == shiftTemplateId &&
      other.extraHours == extraHours &&
      other.reason == reason;

    @override
    int get hashCode =>
        employeeId.hashCode +
        startsOn.hashCode +
        endsOn.hashCode +
        type.hashCode +
        shiftTemplateId.hashCode +
        extraHours.hashCode +
        reason.hashCode;

  factory ScheduleExceptionRequest.fromJson(Map<String, dynamic> json) => _$ScheduleExceptionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleExceptionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

