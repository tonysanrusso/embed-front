//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'handover_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HandoverRequest {
  /// Returns a new [HandoverRequest] instance.
  HandoverRequest({

    required  this.fromEmployeeId,

    required  this.toEmployeeId,
  });

      /// De quien son las citas
  @JsonKey(
    
    name: r'fromEmployeeId',
    required: true,
    includeIfNull: false,
  )


  final String fromEmployeeId;



      /// Quien las recibe. Tiene que estar activa en el equipo.
  @JsonKey(
    
    name: r'toEmployeeId',
    required: true,
    includeIfNull: false,
  )


  final String toEmployeeId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HandoverRequest &&
      other.fromEmployeeId == fromEmployeeId &&
      other.toEmployeeId == toEmployeeId;

    @override
    int get hashCode =>
        fromEmployeeId.hashCode +
        toEmployeeId.hashCode;

  factory HandoverRequest.fromJson(Map<String, dynamic> json) => _$HandoverRequestFromJson(json);

  Map<String, dynamic> toJson() => _$HandoverRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

