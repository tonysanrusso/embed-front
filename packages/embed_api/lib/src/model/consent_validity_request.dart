//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'consent_validity_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConsentValidityRequest {
  /// Returns a new [ConsentValidityRequest] instance.
  ConsentValidityRequest({

     this.months,
  });

      /// Meses que vale una vez firmado para un servicio: mientras siga vigente no se vuelve a pedir. Sin valor, se firma en cada cita. 
          // minimum: 1
          // maximum: 60
  @JsonKey(
    
    name: r'months',
    required: false,
    includeIfNull: false,
  )


  final int? months;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConsentValidityRequest &&
      other.months == months;

    @override
    int get hashCode =>
        months.hashCode;

  factory ConsentValidityRequest.fromJson(Map<String, dynamic> json) => _$ConsentValidityRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ConsentValidityRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

