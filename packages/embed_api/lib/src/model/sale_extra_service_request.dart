//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'sale_extra_service_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleExtraServiceRequest {
  /// Returns a new [SaleExtraServiceRequest] instance.
  SaleExtraServiceRequest({

    required  this.serviceId,

     this.variantId,

    required  this.professionalId,

     this.roomId,

     this.startedAt,

     this.finishedAt,
  });

  @JsonKey(
    
    name: r'serviceId',
    required: true,
    includeIfNull: false,
  )


  final String serviceId;



  @JsonKey(
    
    name: r'variantId',
    required: false,
    includeIfNull: false,
  )


  final String? variantId;



      /// Quien lo hizo
  @JsonKey(
    
    name: r'professionalId',
    required: true,
    includeIfNull: false,
  )


  final String professionalId;



      /// La cabina. Sin ella, si el servicio la usa, la de lo ultimo que se le hizo en la cita si vale para el, y si no la primera que valga: ya ocurrio y no reserva hueco. 
  @JsonKey(
    
    name: r'roomId',
    required: false,
    includeIfNull: false,
  )


  final String? roomId;



      /// Cuando empezo. Sin el, justo despues de lo ultimo que se le hizo en la cita.
  @JsonKey(
    
    name: r'startedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? startedAt;



      /// Cuando acabo. Sin el, lo que dura el servicio en el catalogo.
  @JsonKey(
    
    name: r'finishedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? finishedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleExtraServiceRequest &&
      other.serviceId == serviceId &&
      other.variantId == variantId &&
      other.professionalId == professionalId &&
      other.roomId == roomId &&
      other.startedAt == startedAt &&
      other.finishedAt == finishedAt;

    @override
    int get hashCode =>
        serviceId.hashCode +
        variantId.hashCode +
        professionalId.hashCode +
        roomId.hashCode +
        startedAt.hashCode +
        finishedAt.hashCode;

  factory SaleExtraServiceRequest.fromJson(Map<String, dynamic> json) => _$SaleExtraServiceRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaleExtraServiceRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

