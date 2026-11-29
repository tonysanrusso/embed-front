//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/day_hours_slot.dart';
import 'package:json_annotation/json_annotation.dart';

part 'special_day_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SpecialDayResponse {
  /// Returns a new [SpecialDayResponse] instance.
  SpecialDayResponse({

    required  this.date,

     this.reason,

    required  this.slots,
  });

  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;



  @JsonKey(
    
    name: r'slots',
    required: true,
    includeIfNull: false,
  )


  final List<DayHoursSlot> slots;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SpecialDayResponse &&
      other.date == date &&
      other.reason == reason &&
      other.slots == slots;

    @override
    int get hashCode =>
        date.hashCode +
        reason.hashCode +
        slots.hashCode;

  factory SpecialDayResponse.fromJson(Map<String, dynamic> json) => _$SpecialDayResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SpecialDayResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

