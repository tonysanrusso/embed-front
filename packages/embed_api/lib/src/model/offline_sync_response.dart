//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/offline_action_result.dart';
import 'package:json_annotation/json_annotation.dart';

part 'offline_sync_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OfflineSyncResponse {
  /// Returns a new [OfflineSyncResponse] instance.
  OfflineSyncResponse({

    required  this.results,
  });

      /// Un resultado por accion, en el orden en que llegaron
  @JsonKey(
    
    name: r'results',
    required: true,
    includeIfNull: false,
  )


  final List<OfflineActionResult> results;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OfflineSyncResponse &&
      other.results == results;

    @override
    int get hashCode =>
        results.hashCode;

  factory OfflineSyncResponse.fromJson(Map<String, dynamic> json) => _$OfflineSyncResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OfflineSyncResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

