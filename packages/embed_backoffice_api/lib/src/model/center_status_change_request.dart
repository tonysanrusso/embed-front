//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_status_change_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterStatusChangeRequest {
  /// Returns a new [CenterStatusChangeRequest] instance.
  CenterStatusChangeRequest({

    required  this.status,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final CenterStatus status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterStatusChangeRequest &&
      other.status == status;

    @override
    int get hashCode =>
        status.hashCode;

  factory CenterStatusChangeRequest.fromJson(Map<String, dynamic> json) => _$CenterStatusChangeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CenterStatusChangeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

