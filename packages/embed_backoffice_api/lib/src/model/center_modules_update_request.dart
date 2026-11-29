//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_module.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_modules_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterModulesUpdateRequest {
  /// Returns a new [CenterModulesUpdateRequest] instance.
  CenterModulesUpdateRequest({

    required  this.modules,
  });

  @JsonKey(
    
    name: r'modules',
    required: true,
    includeIfNull: false,
  )


  final List<CenterModule> modules;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterModulesUpdateRequest &&
      other.modules == modules;

    @override
    int get hashCode =>
        modules.hashCode;

  factory CenterModulesUpdateRequest.fromJson(Map<String, dynamic> json) => _$CenterModulesUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CenterModulesUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

