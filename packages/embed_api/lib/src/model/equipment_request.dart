//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'equipment_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EquipmentRequest {
  /// Returns a new [EquipmentRequest] instance.
  EquipmentRequest({

    required  this.name,

     this.sortOrder = 0,

     this.active = true,
  });

      /// Unico dentro de la sede
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



          // minimum: 0
          // maximum: 999
  @JsonKey(
    defaultValue: 0,
    name: r'sortOrder',
    required: false,
    includeIfNull: false,
  )


  final int? sortOrder;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EquipmentRequest &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        name.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory EquipmentRequest.fromJson(Map<String, dynamic> json) => _$EquipmentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EquipmentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

