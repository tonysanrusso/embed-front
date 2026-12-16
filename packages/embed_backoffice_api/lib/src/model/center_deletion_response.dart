//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_deletion_account.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_deletion_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterDeletionResponse {
  /// Returns a new [CenterDeletionResponse] instance.
  CenterDeletionResponse({

    required  this.centerId,

    required  this.tradeName,

    required  this.clients,

    required  this.appointments,

    required  this.sales,

    required  this.signedDocuments,

    required  this.photos,

    required  this.devices,

     this.lastFullExportAt,

    required  this.accounts,
  });

  @JsonKey(
    
    name: r'centerId',
    required: true,
    includeIfNull: false,
  )


  final String centerId;



      /// El nombre que hay que escribir para confirmar
  @JsonKey(
    
    name: r'tradeName',
    required: true,
    includeIfNull: false,
  )


  final String tradeName;



  @JsonKey(
    
    name: r'clients',
    required: true,
    includeIfNull: false,
  )


  final int clients;



  @JsonKey(
    
    name: r'appointments',
    required: true,
    includeIfNull: false,
  )


  final int appointments;



      /// Ventas cobradas
  @JsonKey(
    
    name: r'sales',
    required: true,
    includeIfNull: false,
  )


  final int sales;



  @JsonKey(
    
    name: r'signedDocuments',
    required: true,
    includeIfNull: false,
  )


  final int signedDocuments;



  @JsonKey(
    
    name: r'photos',
    required: true,
    includeIfNull: false,
  )


  final int photos;



      /// Tablets y navegadores vinculados
  @JsonKey(
    
    name: r'devices',
    required: true,
    includeIfNull: false,
  )


  final int devices;



      /// Ultima vez que el centro pidio la exportacion completa de sus datos. Sin ella, nunca la ha pedido. 
  @JsonKey(
    
    name: r'lastFullExportAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? lastFullExportAt;



  @JsonKey(
    
    name: r'accounts',
    required: true,
    includeIfNull: false,
  )


  final List<CenterDeletionAccount> accounts;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterDeletionResponse &&
      other.centerId == centerId &&
      other.tradeName == tradeName &&
      other.clients == clients &&
      other.appointments == appointments &&
      other.sales == sales &&
      other.signedDocuments == signedDocuments &&
      other.photos == photos &&
      other.devices == devices &&
      other.lastFullExportAt == lastFullExportAt &&
      other.accounts == accounts;

    @override
    int get hashCode =>
        centerId.hashCode +
        tradeName.hashCode +
        clients.hashCode +
        appointments.hashCode +
        sales.hashCode +
        signedDocuments.hashCode +
        photos.hashCode +
        devices.hashCode +
        lastFullExportAt.hashCode +
        accounts.hashCode;

  factory CenterDeletionResponse.fromJson(Map<String, dynamic> json) => _$CenterDeletionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CenterDeletionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

