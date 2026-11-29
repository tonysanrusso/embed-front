//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/time_range.dart';
import 'package:embed_api/src/model/work_day_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'work_day_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WorkDayResponse {
  /// Returns a new [WorkDayResponse] instance.
  WorkDayResponse({

    required  this.employeeId,

    required  this.date,

    required  this.status,

    required  this.segments,
  });

  @JsonKey(
    
    name: r'employeeId',
    required: true,
    includeIfNull: false,
  )


  final String employeeId;



  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final WorkDayStatus status;



      /// Tramos en los que trabaja, ordenados y sin solapes. Vacio si no trabaja.
  @JsonKey(
    
    name: r'segments',
    required: true,
    includeIfNull: false,
  )


  final List<TimeRange> segments;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WorkDayResponse &&
      other.employeeId == employeeId &&
      other.date == date &&
      other.status == status &&
      other.segments == segments;

    @override
    int get hashCode =>
        employeeId.hashCode +
        date.hashCode +
        status.hashCode +
        segments.hashCode;

  factory WorkDayResponse.fromJson(Map<String, dynamic> json) => _$WorkDayResponseFromJson(json);

  Map<String, dynamic> toJson() => _$WorkDayResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

