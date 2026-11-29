//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/clinical_resource.dart';
import 'package:json_annotation/json_annotation.dart';

part 'clinical_access_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClinicalAccessResponse {
  /// Returns a new [ClinicalAccessResponse] instance.
  ClinicalAccessResponse({

    required  this.id,

    required  this.employeeId,

     this.employeeName,

    required  this.clientId,

     this.clientName,

    required  this.resource,

     this.resourceId,

    required  this.accessedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'employeeId',
    required: true,
    includeIfNull: false,
  )


  final String employeeId;



  @JsonKey(
    
    name: r'employeeName',
    required: false,
    includeIfNull: false,
  )


  final String? employeeName;



  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'clientName',
    required: false,
    includeIfNull: false,
  )


  final String? clientName;



  @JsonKey(
    
    name: r'resource',
    required: true,
    includeIfNull: false,
  )


  final ClinicalResource resource;



      /// El elemento visto. Falta si se abrio la ficha entera.
  @JsonKey(
    
    name: r'resourceId',
    required: false,
    includeIfNull: false,
  )


  final String? resourceId;



  @JsonKey(
    
    name: r'accessedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime accessedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClinicalAccessResponse &&
      other.id == id &&
      other.employeeId == employeeId &&
      other.employeeName == employeeName &&
      other.clientId == clientId &&
      other.clientName == clientName &&
      other.resource == resource &&
      other.resourceId == resourceId &&
      other.accessedAt == accessedAt;

    @override
    int get hashCode =>
        id.hashCode +
        employeeId.hashCode +
        employeeName.hashCode +
        clientId.hashCode +
        clientName.hashCode +
        resource.hashCode +
        resourceId.hashCode +
        accessedAt.hashCode;

  factory ClinicalAccessResponse.fromJson(Map<String, dynamic> json) => _$ClinicalAccessResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClinicalAccessResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

