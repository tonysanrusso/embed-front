//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'time_range.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TimeRange {
  /// Returns a new [TimeRange] instance.
  TimeRange({

    required  this.startsAt,

    required  this.endsAt,
  });

  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final String startsAt;



      /// Posterior a startsAt
  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final String endsAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TimeRange &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt;

    @override
    int get hashCode =>
        startsAt.hashCode +
        endsAt.hashCode;

  factory TimeRange.fromJson(Map<String, dynamic> json) => _$TimeRangeFromJson(json);

  Map<String, dynamic> toJson() => _$TimeRangeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

