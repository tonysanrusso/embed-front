//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'employee_services_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EmployeeServicesRequest {
  /// Returns a new [EmployeeServicesRequest] instance.
  EmployeeServicesRequest({

    required  this.serviceIds,
  });

  @JsonKey(
    
    name: r'serviceIds',
    required: true,
    includeIfNull: false,
  )


  final Set<String> serviceIds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EmployeeServicesRequest &&
      other.serviceIds == serviceIds;

    @override
    int get hashCode =>
        serviceIds.hashCode;

  factory EmployeeServicesRequest.fromJson(Map<String, dynamic> json) => _$EmployeeServicesRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeServicesRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

