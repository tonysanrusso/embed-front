//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'template_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateUpdateRequest {
  /// Returns a new [TemplateUpdateRequest] instance.
  TemplateUpdateRequest({

    required  this.name,

     this.active = true,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateUpdateRequest &&
      other.name == name &&
      other.active == active;

    @override
    int get hashCode =>
        name.hashCode +
        active.hashCode;

  factory TemplateUpdateRequest.fromJson(Map<String, dynamic> json) => _$TemplateUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

