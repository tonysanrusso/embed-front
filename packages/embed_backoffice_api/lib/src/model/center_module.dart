//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_module_code.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_module.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterModule {
  /// Returns a new [CenterModule] instance.
  CenterModule({

    required  this.module,

    required  this.enabled,
  });

  @JsonKey(
    
    name: r'module',
    required: true,
    includeIfNull: false,
  )


  final CenterModuleCode module;



  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterModule &&
      other.module == module &&
      other.enabled == enabled;

    @override
    int get hashCode =>
        module.hashCode +
        enabled.hashCode;

  factory CenterModule.fromJson(Map<String, dynamic> json) => _$CenterModuleFromJson(json);

  Map<String, dynamic> toJson() => _$CenterModuleToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

