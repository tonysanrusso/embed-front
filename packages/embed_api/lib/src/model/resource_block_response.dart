//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/resource_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resource_block_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResourceBlockResponse {
  /// Returns a new [ResourceBlockResponse] instance.
  ResourceBlockResponse({

    required  this.id,

    required  this.resourceType,

    required  this.resourceId,

    required  this.startsAt,

    required  this.endsAt,

     this.reason,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'resourceType',
    required: true,
    includeIfNull: false,
  )


  final ResourceType resourceType;



  @JsonKey(
    
    name: r'resourceId',
    required: true,
    includeIfNull: false,
  )


  final String resourceId;



  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ResourceBlockResponse &&
      other.id == id &&
      other.resourceType == resourceType &&
      other.resourceId == resourceId &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.reason == reason;

    @override
    int get hashCode =>
        id.hashCode +
        resourceType.hashCode +
        resourceId.hashCode +
        startsAt.hashCode +
        endsAt.hashCode +
        reason.hashCode;

  factory ResourceBlockResponse.fromJson(Map<String, dynamic> json) => _$ResourceBlockResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ResourceBlockResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

