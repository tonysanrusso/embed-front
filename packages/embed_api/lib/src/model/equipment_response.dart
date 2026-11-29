//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'equipment_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EquipmentResponse {
  /// Returns a new [EquipmentResponse] instance.
  EquipmentResponse({

    required  this.id,

    required  this.branchId,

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
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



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
    bool operator ==(Object other) => identical(this, other) || other is EquipmentResponse &&
      other.id == id &&
      other.branchId == branchId &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        branchId.hashCode +
        name.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory EquipmentResponse.fromJson(Map<String, dynamic> json) => _$EquipmentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$EquipmentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

