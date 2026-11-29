//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'day_hours_slot.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DayHoursSlot {
  /// Returns a new [DayHoursSlot] instance.
  DayHoursSlot({

    required  this.opensAt,

    required  this.closesAt,
  });

  @JsonKey(
    
    name: r'opensAt',
    required: true,
    includeIfNull: false,
  )


  final String opensAt;



      /// Posterior a opensAt
  @JsonKey(
    
    name: r'closesAt',
    required: true,
    includeIfNull: false,
  )


  final String closesAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DayHoursSlot &&
      other.opensAt == opensAt &&
      other.closesAt == closesAt;

    @override
    int get hashCode =>
        opensAt.hashCode +
        closesAt.hashCode;

  factory DayHoursSlot.fromJson(Map<String, dynamic> json) => _$DayHoursSlotFromJson(json);

  Map<String, dynamic> toJson() => _$DayHoursSlotToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

