//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'room_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomRequest {
  /// Returns a new [RoomRequest] instance.
  RoomRequest({

    required  this.name,

     this.color,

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



      /// Color con el que aparece en la agenda
  @JsonKey(
    
    name: r'color',
    required: false,
    includeIfNull: false,
  )


  final String? color;



      /// Posicion de su columna en la vista de agenda por cabina
          // minimum: 0
          // maximum: 999
  @JsonKey(
    defaultValue: 0,
    name: r'sortOrder',
    required: false,
    includeIfNull: false,
  )


  final int? sortOrder;



      /// false la retira sin borrar su historial
  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RoomRequest &&
      other.name == name &&
      other.color == color &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        name.hashCode +
        color.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory RoomRequest.fromJson(Map<String, dynamic> json) => _$RoomRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RoomRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

