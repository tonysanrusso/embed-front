//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/day_hours_slot.dart';
import 'package:json_annotation/json_annotation.dart';

part 'special_day_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SpecialDayRequest {
  /// Returns a new [SpecialDayRequest] instance.
  SpecialDayRequest({

     this.reason,

    required  this.slots,
  });

  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;



      /// Los tramos en los que abre. No pueden pisarse; con horario partido, dos.
  @JsonKey(
    
    name: r'slots',
    required: true,
    includeIfNull: false,
  )


  final List<DayHoursSlot> slots;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SpecialDayRequest &&
      other.reason == reason &&
      other.slots == slots;

    @override
    int get hashCode =>
        reason.hashCode +
        slots.hashCode;

  factory SpecialDayRequest.fromJson(Map<String, dynamic> json) => _$SpecialDayRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SpecialDayRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

