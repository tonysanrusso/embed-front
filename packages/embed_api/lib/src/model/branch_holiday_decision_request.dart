//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'branch_holiday_decision_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BranchHolidayDecisionRequest {
  /// Returns a new [BranchHolidayDecisionRequest] instance.
  BranchHolidayDecisionRequest({

    required  this.open,
  });

  @JsonKey(
    
    name: r'open',
    required: true,
    includeIfNull: false,
  )


  final bool open;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BranchHolidayDecisionRequest &&
      other.open == open;

    @override
    int get hashCode =>
        open.hashCode;

  factory BranchHolidayDecisionRequest.fromJson(Map<String, dynamic> json) => _$BranchHolidayDecisionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BranchHolidayDecisionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

