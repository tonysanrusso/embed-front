//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_tag_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientTagRequest {
  /// Returns a new [ClientTagRequest] instance.
  ClientTagRequest({

    required  this.name,

     this.color,

     this.active = true,
  });

      /// Unico en el centro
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
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientTagRequest &&
      other.name == name &&
      other.color == color &&
      other.active == active;

    @override
    int get hashCode =>
        name.hashCode +
        color.hashCode +
        active.hashCode;

  factory ClientTagRequest.fromJson(Map<String, dynamic> json) => _$ClientTagRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClientTagRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

