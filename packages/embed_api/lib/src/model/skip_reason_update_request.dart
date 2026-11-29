//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'skip_reason_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SkipReasonUpdateRequest {
  /// Returns a new [SkipReasonUpdateRequest] instance.
  SkipReasonUpdateRequest({

    required  this.description,

     this.active = true,
  });

  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: false,
  )


  final String description;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SkipReasonUpdateRequest &&
      other.description == description &&
      other.active == active;

    @override
    int get hashCode =>
        description.hashCode +
        active.hashCode;

  factory SkipReasonUpdateRequest.fromJson(Map<String, dynamic> json) => _$SkipReasonUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SkipReasonUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

