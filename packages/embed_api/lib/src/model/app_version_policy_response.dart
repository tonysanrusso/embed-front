//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'app_version_policy_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppVersionPolicyResponse {
  /// Returns a new [AppVersionPolicyResponse] instance.
  AppVersionPolicyResponse({

    required  this.minSupportedVersion,
  });

      /// Version semantica minima (por ejemplo 1.4.0). Una app con una version anterior tiene que actualizarse antes de continuar. La comparacion la hace la app. 
  @JsonKey(
    
    name: r'minSupportedVersion',
    required: true,
    includeIfNull: false,
  )


  final String minSupportedVersion;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppVersionPolicyResponse &&
      other.minSupportedVersion == minSupportedVersion;

    @override
    int get hashCode =>
        minSupportedVersion.hashCode;

  factory AppVersionPolicyResponse.fromJson(Map<String, dynamic> json) => _$AppVersionPolicyResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AppVersionPolicyResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

