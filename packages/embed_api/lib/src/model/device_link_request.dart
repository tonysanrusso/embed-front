//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/device_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_link_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeviceLinkRequest {
  /// Returns a new [DeviceLinkRequest] instance.
  DeviceLinkRequest({

    required  this.deviceName,

    required  this.deviceType,
  });

      /// Nombre con el que el administrador reconocera el dispositivo
  @JsonKey(
    
    name: r'deviceName',
    required: true,
    includeIfNull: false,
  )


  final String deviceName;



  @JsonKey(
    
    name: r'deviceType',
    required: true,
    includeIfNull: false,
  )


  final DeviceType deviceType;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeviceLinkRequest &&
      other.deviceName == deviceName &&
      other.deviceType == deviceType;

    @override
    int get hashCode =>
        deviceName.hashCode +
        deviceType.hashCode;

  factory DeviceLinkRequest.fromJson(Map<String, dynamic> json) => _$DeviceLinkRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceLinkRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

