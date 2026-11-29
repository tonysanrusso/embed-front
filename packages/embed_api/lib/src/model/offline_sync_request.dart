//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/offline_action_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'offline_sync_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OfflineSyncRequest {
  /// Returns a new [OfflineSyncRequest] instance.
  OfflineSyncRequest({

    required  this.actions,
  });

  @JsonKey(
    
    name: r'actions',
    required: true,
    includeIfNull: false,
  )


  final List<OfflineActionRequest> actions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OfflineSyncRequest &&
      other.actions == actions;

    @override
    int get hashCode =>
        actions.hashCode;

  factory OfflineSyncRequest.fromJson(Map<String, dynamic> json) => _$OfflineSyncRequestFromJson(json);

  Map<String, dynamic> toJson() => _$OfflineSyncRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

