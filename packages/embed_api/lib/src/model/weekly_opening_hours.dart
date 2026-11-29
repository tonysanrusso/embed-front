//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/opening_hours_slot.dart';
import 'package:json_annotation/json_annotation.dart';

part 'weekly_opening_hours.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WeeklyOpeningHours {
  /// Returns a new [WeeklyOpeningHours] instance.
  WeeklyOpeningHours({

    required  this.slots,
  });

  @JsonKey(
    
    name: r'slots',
    required: true,
    includeIfNull: false,
  )


  final List<OpeningHoursSlot> slots;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WeeklyOpeningHours &&
      other.slots == slots;

    @override
    int get hashCode =>
        slots.hashCode;

  factory WeeklyOpeningHours.fromJson(Map<String, dynamic> json) => _$WeeklyOpeningHoursFromJson(json);

  Map<String, dynamic> toJson() => _$WeeklyOpeningHoursToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

