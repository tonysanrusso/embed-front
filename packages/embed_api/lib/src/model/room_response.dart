//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'room_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomResponse {
  /// Returns a new [RoomResponse] instance.
  RoomResponse({

    required  this.id,

    required  this.branchId,

    required  this.name,

     this.color,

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
    
    name: r'color',
    required: false,
    includeIfNull: false,
  )


  final String? color;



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
    bool operator ==(Object other) => identical(this, other) || other is RoomResponse &&
      other.id == id &&
      other.branchId == branchId &&
      other.name == name &&
      other.color == color &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        branchId.hashCode +
        name.hashCode +
        color.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory RoomResponse.fromJson(Map<String, dynamic> json) => _$RoomResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RoomResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

