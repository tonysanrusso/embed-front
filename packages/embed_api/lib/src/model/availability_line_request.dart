//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'availability_line_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AvailabilityLineRequest {
  /// Returns a new [AvailabilityLineRequest] instance.
  AvailabilityLineRequest({

    required  this.serviceId,

     this.variantId,

    required  this.professionalId,
  });

  @JsonKey(
    
    name: r'serviceId',
    required: true,
    includeIfNull: false,
  )


  final String serviceId;



      /// Variante del servicio, si se reserva una
  @JsonKey(
    
    name: r'variantId',
    required: false,
    includeIfNull: false,
  )


  final String? variantId;



      /// Tiene que estar habilitada para el servicio
  @JsonKey(
    
    name: r'professionalId',
    required: true,
    includeIfNull: false,
  )


  final String professionalId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AvailabilityLineRequest &&
      other.serviceId == serviceId &&
      other.variantId == variantId &&
      other.professionalId == professionalId;

    @override
    int get hashCode =>
        serviceId.hashCode +
        variantId.hashCode +
        professionalId.hashCode;

  factory AvailabilityLineRequest.fromJson(Map<String, dynamic> json) => _$AvailabilityLineRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AvailabilityLineRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

