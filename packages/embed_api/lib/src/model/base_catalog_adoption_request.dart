//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/base_catalog_adoption_request_services_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'base_catalog_adoption_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BaseCatalogAdoptionRequest {
  /// Returns a new [BaseCatalogAdoptionRequest] instance.
  BaseCatalogAdoptionRequest({

     this.professionalIds,

    required  this.services,
  });

      /// Quienes hacen los servicios que se adoptan. Sin nadie quedan creados pero no se pueden reservar hasta que se diga, servicio a servicio, quien los hace. 
  @JsonKey(
    
    name: r'professionalIds',
    required: false,
    includeIfNull: false,
  )


  final Set<String>? professionalIds;



  @JsonKey(
    
    name: r'services',
    required: true,
    includeIfNull: false,
  )


  final List<BaseCatalogAdoptionRequestServicesInner> services;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BaseCatalogAdoptionRequest &&
      other.professionalIds == professionalIds &&
      other.services == services;

    @override
    int get hashCode =>
        professionalIds.hashCode +
        services.hashCode;

  factory BaseCatalogAdoptionRequest.fromJson(Map<String, dynamic> json) => _$BaseCatalogAdoptionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BaseCatalogAdoptionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

