//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'base_template_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseTemplateUpdateRequest {
  /// Returns a new [BaseTemplateUpdateRequest] instance.
  BaseTemplateUpdateRequest({

    required  this.name,

    required  this.active,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Si no, deja de ofrecerse a los centros. Las copias que ya tienen no cambian.
  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseTemplateUpdateRequest &&
      other.name == name &&
      other.active == active;

    @override
    int get hashCode =>
        name.hashCode +
        active.hashCode;

  factory BaseTemplateUpdateRequest.fromJson(Map<String, dynamic> json) => _$BaseTemplateUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BaseTemplateUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

