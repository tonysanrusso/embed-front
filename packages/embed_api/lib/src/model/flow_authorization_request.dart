//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/authorization_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'flow_authorization_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FlowAuthorizationRequest {
  /// Returns a new [FlowAuthorizationRequest] instance.
  FlowAuthorizationRequest({

    required  this.type,

    required  this.accepted,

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
    
    name: r'accepted',
    required: true,
    includeIfNull: false,
  )


  final bool accepted;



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
    bool operator ==(Object other) => identical(this, other) || other is FlowAuthorizationRequest &&
      other.type == type &&
      other.accepted == accepted &&
      other.guardianName == guardianName &&
      other.guardianDocument == guardianDocument;

    @override
    int get hashCode =>
        type.hashCode +
        accepted.hashCode +
        guardianName.hashCode +
        guardianDocument.hashCode;

  factory FlowAuthorizationRequest.fromJson(Map<String, dynamic> json) => _$FlowAuthorizationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$FlowAuthorizationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

