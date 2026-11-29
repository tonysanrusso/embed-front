//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'screen_lock_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ScreenLockRequest {
  /// Returns a new [ScreenLockRequest] instance.
  ScreenLockRequest({

    required  this.sessionLockMinutes,

    required  this.lockOnScreenOff,
  });

      /// Minutos sin uso
          // minimum: 1
          // maximum: 120
  @JsonKey(
    
    name: r'sessionLockMinutes',
    required: true,
    includeIfNull: false,
  )


  final int sessionLockMinutes;



      /// Ademas, en cuanto la tablet apaga la pantalla
  @JsonKey(
    
    name: r'lockOnScreenOff',
    required: true,
    includeIfNull: false,
  )


  final bool lockOnScreenOff;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ScreenLockRequest &&
      other.sessionLockMinutes == sessionLockMinutes &&
      other.lockOnScreenOff == lockOnScreenOff;

    @override
    int get hashCode =>
        sessionLockMinutes.hashCode +
        lockOnScreenOff.hashCode;

  factory ScreenLockRequest.fromJson(Map<String, dynamic> json) => _$ScreenLockRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ScreenLockRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

