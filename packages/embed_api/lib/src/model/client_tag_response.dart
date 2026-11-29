//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_tag_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientTagResponse {
  /// Returns a new [ClientTagResponse] instance.
  ClientTagResponse({

    required  this.id,

    required  this.name,

     this.color,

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
    
    name: r'color',
    required: false,
    includeIfNull: false,
  )


  final String? color;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientTagResponse &&
      other.id == id &&
      other.name == name &&
      other.color == color &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        color.hashCode +
        active.hashCode;

  factory ClientTagResponse.fromJson(Map<String, dynamic> json) => _$ClientTagResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientTagResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

