//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'employee_block_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EmployeeBlockRequest {
  /// Returns a new [EmployeeBlockRequest] instance.
  EmployeeBlockRequest({

    required  this.employeeId,

    required  this.startsAt,

    required  this.endsAt,

    required  this.reason,
  });

  @JsonKey(
    
    name: r'employeeId',
    required: true,
    includeIfNull: false,
  )


  final String employeeId;



  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



      /// Posterior a startsAt
  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EmployeeBlockRequest &&
      other.employeeId == employeeId &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.reason == reason;

    @override
    int get hashCode =>
        employeeId.hashCode +
        startsAt.hashCode +
        endsAt.hashCode +
        reason.hashCode;

  factory EmployeeBlockRequest.fromJson(Map<String, dynamic> json) => _$EmployeeBlockRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeBlockRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

