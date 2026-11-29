//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/authorization_type.dart';
import 'package:embed_api/src/model/authorization_decision.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_authorization_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientAuthorizationRequest {
  /// Returns a new [ClientAuthorizationRequest] instance.
  ClientAuthorizationRequest({

    required  this.type,

    required  this.decision,

     this.guardianName,

     this.guardianDocument,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final AuthorizationType type;



  @JsonKey(
    
    name: r'decision',
    required: true,
    includeIfNull: false,
  )


  final AuthorizationDecision decision;



      /// Madre, padre o tutor que firma tambien, si la clienta es menor de edad
  @JsonKey(
    
    name: r'guardianName',
    required: false,
    includeIfNull: false,
  )


  final String? guardianName;



  @JsonKey(
    
    name: r'guardianDocument',
    required: false,
    includeIfNull: false,
  )


  final String? guardianDocument;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientAuthorizationRequest &&
      other.type == type &&
      other.decision == decision &&
      other.guardianName == guardianName &&
      other.guardianDocument == guardianDocument;

    @override
    int get hashCode =>
        type.hashCode +
        decision.hashCode +
        guardianName.hashCode +
        guardianDocument.hashCode;

  factory ClientAuthorizationRequest.fromJson(Map<String, dynamic> json) => _$ClientAuthorizationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClientAuthorizationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

