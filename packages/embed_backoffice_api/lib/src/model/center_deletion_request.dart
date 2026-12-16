//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'center_deletion_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterDeletionRequest {
  /// Returns a new [CenterDeletionRequest] instance.
  CenterDeletionRequest({

    required  this.tradeName,
  });

      /// El nombre comercial del centro, escrito a mano. No distingue mayusculas.
  @JsonKey(
    
    name: r'tradeName',
    required: true,
    includeIfNull: false,
  )


  final String tradeName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterDeletionRequest &&
      other.tradeName == tradeName;

    @override
    int get hashCode =>
        tradeName.hashCode;

  factory CenterDeletionRequest.fromJson(Map<String, dynamic> json) => _$CenterDeletionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CenterDeletionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

