//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'device_link_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeviceLinkResponse {
  /// Returns a new [DeviceLinkResponse] instance.
  DeviceLinkResponse({

    required  this.deviceId,

    required  this.deviceToken,

    required  this.centerId,
  });

  @JsonKey(
    
    name: r'deviceId',
    required: true,
    includeIfNull: false,
  )


  final String deviceId;



      /// Token del dispositivo. La app lo guarda cifrado y lo envia en la cabecera X-Device-Token al entrar. No se puede volver a consultar. 
  @JsonKey(
    
    name: r'deviceToken',
    required: true,
    includeIfNull: false,
  )


  final String deviceToken;



  @JsonKey(
    
    name: r'centerId',
    required: true,
    includeIfNull: false,
  )


  final String centerId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeviceLinkResponse &&
      other.deviceId == deviceId &&
      other.deviceToken == deviceToken &&
      other.centerId == centerId;

    @override
    int get hashCode =>
        deviceId.hashCode +
        deviceToken.hashCode +
        centerId.hashCode;

  factory DeviceLinkResponse.fromJson(Map<String, dynamic> json) => _$DeviceLinkResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceLinkResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

