//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/activity_actor.dart';
import 'package:json_annotation/json_annotation.dart';

part 'activity_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActivityResponse {
  /// Returns a new [ActivityResponse] instance.
  ActivityResponse({

    required  this.id,

    required  this.occurredAt,

    required  this.actorType,

     this.actorName,

    required  this.action,

     this.entityType,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'occurredAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime occurredAt;



  @JsonKey(
    
    name: r'actorType',
    required: true,
    includeIfNull: false,
  )


  final ActivityActor actorType;



      /// Nombre del empleado. No viene si lo hizo la plataforma o el sistema.
  @JsonKey(
    
    name: r'actorName',
    required: false,
    includeIfNull: false,
  )


  final String? actorName;



      /// Codigo de lo que se hizo
  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  )


  final String action;



      /// Sobre que se hizo
  @JsonKey(
    
    name: r'entityType',
    required: false,
    includeIfNull: false,
  )


  final String? entityType;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActivityResponse &&
      other.id == id &&
      other.occurredAt == occurredAt &&
      other.actorType == actorType &&
      other.actorName == actorName &&
      other.action == action &&
      other.entityType == entityType;

    @override
    int get hashCode =>
        id.hashCode +
        occurredAt.hashCode +
        actorType.hashCode +
        actorName.hashCode +
        action.hashCode +
        entityType.hashCode;

  factory ActivityResponse.fromJson(Map<String, dynamic> json) => _$ActivityResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ActivityResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

