//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_alert_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_alert_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientAlertRequest {
  /// Returns a new [ClientAlertRequest] instance.
  ClientAlertRequest({

    required  this.type,

    required  this.description,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ClientAlertType type;



  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: false,
  )


  final String description;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientAlertRequest &&
      other.type == type &&
      other.description == description;

    @override
    int get hashCode =>
        type.hashCode +
        description.hashCode;

  factory ClientAlertRequest.fromJson(Map<String, dynamic> json) => _$ClientAlertRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClientAlertRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

