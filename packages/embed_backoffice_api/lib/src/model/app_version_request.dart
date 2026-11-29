//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'app_version_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppVersionRequest {
  /// Returns a new [AppVersionRequest] instance.
  AppVersionRequest({

    required  this.minSupportedVersion,
  });

      /// Version semantica, tres numeros separados por puntos
  @JsonKey(
    
    name: r'minSupportedVersion',
    required: true,
    includeIfNull: false,
  )


  final String minSupportedVersion;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppVersionRequest &&
      other.minSupportedVersion == minSupportedVersion;

    @override
    int get hashCode =>
        minSupportedVersion.hashCode;

  factory AppVersionRequest.fromJson(Map<String, dynamic> json) => _$AppVersionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AppVersionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

