//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'awaiting_consent_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AwaitingConsentResponse {
  /// Returns a new [AwaitingConsentResponse] instance.
  AwaitingConsentResponse({

    required  this.lineIds,
  });

      /// Lineas de cita, de cualquier cita del dia
  @JsonKey(
    
    name: r'lineIds',
    required: true,
    includeIfNull: false,
  )


  final Set<String> lineIds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AwaitingConsentResponse &&
      other.lineIds == lineIds;

    @override
    int get hashCode =>
        lineIds.hashCode;

  factory AwaitingConsentResponse.fromJson(Map<String, dynamic> json) => _$AwaitingConsentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AwaitingConsentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

