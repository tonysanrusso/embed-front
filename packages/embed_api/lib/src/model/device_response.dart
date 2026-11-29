//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/device_status.dart';
import 'package:embed_api/src/model/device_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeviceResponse {
  /// Returns a new [DeviceResponse] instance.
  DeviceResponse({

    required  this.id,

    required  this.name,

    required  this.type,

    required  this.status,

    required  this.linkedAt,

     this.lastUsedAt,

     this.unlinkedAt,

    required  this.currentDevice,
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
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final DeviceType type;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final DeviceStatus status;



  @JsonKey(
    
    name: r'linkedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime linkedAt;



      /// Ultimo uso, con una precision de pocos minutos
  @JsonKey(
    
    name: r'lastUsedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? lastUsedAt;



  @JsonKey(
    
    name: r'unlinkedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? unlinkedAt;



      /// Es el dispositivo desde el que se hace esta consulta
  @JsonKey(
    
    name: r'currentDevice',
    required: true,
    includeIfNull: false,
  )


  final bool currentDevice;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeviceResponse &&
      other.id == id &&
      other.name == name &&
      other.type == type &&
      other.status == status &&
      other.linkedAt == linkedAt &&
      other.lastUsedAt == lastUsedAt &&
      other.unlinkedAt == unlinkedAt &&
      other.currentDevice == currentDevice;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        type.hashCode +
        status.hashCode +
        linkedAt.hashCode +
        lastUsedAt.hashCode +
        unlinkedAt.hashCode +
        currentDevice.hashCode;

  factory DeviceResponse.fromJson(Map<String, dynamic> json) => _$DeviceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

