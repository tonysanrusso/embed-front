//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_merge_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientMergeRequest {
  /// Returns a new [ClientMergeRequest] instance.
  ClientMergeRequest({

    required  this.duplicateClientId,
  });

      /// La ficha duplicada, que queda absorbida y deja de poder usarse
  @JsonKey(
    
    name: r'duplicateClientId',
    required: true,
    includeIfNull: false,
  )


  final String duplicateClientId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientMergeRequest &&
      other.duplicateClientId == duplicateClientId;

    @override
    int get hashCode =>
        duplicateClientId.hashCode;

  factory ClientMergeRequest.fromJson(Map<String, dynamic> json) => _$ClientMergeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClientMergeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

