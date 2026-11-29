//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/app_version_platform.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_version_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppVersionResponse {
  /// Returns a new [AppVersionResponse] instance.
  AppVersionResponse({

    required  this.platform,

    required  this.minSupportedVersion,
  });

  @JsonKey(
    
    name: r'platform',
    required: true,
    includeIfNull: false,
  )


  final AppVersionPlatform platform;



  @JsonKey(
    
    name: r'minSupportedVersion',
    required: true,
    includeIfNull: false,
  )


  final String minSupportedVersion;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppVersionResponse &&
      other.platform == platform &&
      other.minSupportedVersion == minSupportedVersion;

    @override
    int get hashCode =>
        platform.hashCode +
        minSupportedVersion.hashCode;

  factory AppVersionResponse.fromJson(Map<String, dynamic> json) => _$AppVersionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AppVersionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

