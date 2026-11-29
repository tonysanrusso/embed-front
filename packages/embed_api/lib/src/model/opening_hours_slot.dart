//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'opening_hours_slot.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OpeningHoursSlot {
  /// Returns a new [OpeningHoursSlot] instance.
  OpeningHoursSlot({

    required  this.dayOfWeek,

    required  this.opensAt,

    required  this.closesAt,
  });

      /// 1 = lunes ... 7 = domingo
          // minimum: 1
          // maximum: 7
  @JsonKey(
    
    name: r'dayOfWeek',
    required: true,
    includeIfNull: false,
  )


  final int dayOfWeek;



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
    bool operator ==(Object other) => identical(this, other) || other is OpeningHoursSlot &&
      other.dayOfWeek == dayOfWeek &&
      other.opensAt == opensAt &&
      other.closesAt == closesAt;

    @override
    int get hashCode =>
        dayOfWeek.hashCode +
        opensAt.hashCode +
        closesAt.hashCode;

  factory OpeningHoursSlot.fromJson(Map<String, dynamic> json) => _$OpeningHoursSlotFromJson(json);

  Map<String, dynamic> toJson() => _$OpeningHoursSlotToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

