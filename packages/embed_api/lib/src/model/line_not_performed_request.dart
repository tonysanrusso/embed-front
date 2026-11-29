//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'line_not_performed_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LineNotPerformedRequest {
  /// Returns a new [LineNotPerformedRequest] instance.
  LineNotPerformedRequest({

    required  this.reason,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LineNotPerformedRequest &&
      other.reason == reason;

    @override
    int get hashCode =>
        reason.hashCode;

  factory LineNotPerformedRequest.fromJson(Map<String, dynamic> json) => _$LineNotPerformedRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LineNotPerformedRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

