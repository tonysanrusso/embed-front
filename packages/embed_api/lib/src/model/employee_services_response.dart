//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'employee_services_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EmployeeServicesResponse {
  /// Returns a new [EmployeeServicesResponse] instance.
  EmployeeServicesResponse({

    required  this.serviceIds,
  });

  @JsonKey(
    
    name: r'serviceIds',
    required: true,
    includeIfNull: false,
  )


  final Set<String> serviceIds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EmployeeServicesResponse &&
      other.serviceIds == serviceIds;

    @override
    int get hashCode =>
        serviceIds.hashCode;

  factory EmployeeServicesResponse.fromJson(Map<String, dynamic> json) => _$EmployeeServicesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeServicesResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

