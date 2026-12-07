//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'platform_user_status_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PlatformUserStatusRequest {
  /// Returns a new [PlatformUserStatusRequest] instance.
  PlatformUserStatusRequest({

    required  this.active,
  });

  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PlatformUserStatusRequest &&
      other.active == active;

    @override
    int get hashCode =>
        active.hashCode;

  factory PlatformUserStatusRequest.fromJson(Map<String, dynamic> json) => _$PlatformUserStatusRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PlatformUserStatusRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

