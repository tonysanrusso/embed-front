//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'branch_holiday_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BranchHolidayResponse {
  /// Returns a new [BranchHolidayResponse] instance.
  BranchHolidayResponse({

    required  this.holidayId,

    required  this.date,

    required  this.name,

    required  this.open,
  });

  @JsonKey(
    
    name: r'holidayId',
    required: true,
    includeIfNull: false,
  )


  final String holidayId;



  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// true si la sede abre ese feriado. Por defecto, cierra.
  @JsonKey(
    
    name: r'open',
    required: true,
    includeIfNull: false,
  )


  final bool open;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BranchHolidayResponse &&
      other.holidayId == holidayId &&
      other.date == date &&
      other.name == name &&
      other.open == open;

    @override
    int get hashCode =>
        holidayId.hashCode +
        date.hashCode +
        name.hashCode +
        open.hashCode;

  factory BranchHolidayResponse.fromJson(Map<String, dynamic> json) => _$BranchHolidayResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BranchHolidayResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

