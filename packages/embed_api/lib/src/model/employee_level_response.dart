//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'employee_level_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EmployeeLevelResponse {
  /// Returns a new [EmployeeLevelResponse] instance.
  EmployeeLevelResponse({

    required  this.id,

    required  this.name,

    required  this.sortOrder,

    required  this.active,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'sortOrder',
    required: true,
    includeIfNull: false,
  )


  final int sortOrder;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EmployeeLevelResponse &&
      other.id == id &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory EmployeeLevelResponse.fromJson(Map<String, dynamic> json) => _$EmployeeLevelResponseFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeLevelResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

