//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/waitlist_status.dart';
import 'package:embed_api/src/model/appointment_client.dart';
import 'package:json_annotation/json_annotation.dart';

part 'waitlist_entry_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WaitlistEntryResponse {
  /// Returns a new [WaitlistEntryResponse] instance.
  WaitlistEntryResponse({

    required  this.id,

    required  this.client,

    required  this.serviceId,

     this.variantId,

     this.professionalId,

    required  this.preferredFrom,

    required  this.preferredTo,

     this.notes,

    required  this.status,

     this.bookedAppointmentId,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'client',
    required: true,
    includeIfNull: false,
  )


  final AppointmentClient client;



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



  @JsonKey(
    
    name: r'professionalId',
    required: false,
    includeIfNull: false,
  )


  final String? professionalId;



  @JsonKey(
    
    name: r'preferredFrom',
    required: true,
    includeIfNull: false,
  )


  final String preferredFrom;



  @JsonKey(
    
    name: r'preferredTo',
    required: true,
    includeIfNull: false,
  )


  final String preferredTo;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final WaitlistStatus status;



  @JsonKey(
    
    name: r'bookedAppointmentId',
    required: false,
    includeIfNull: false,
  )


  final String? bookedAppointmentId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WaitlistEntryResponse &&
      other.id == id &&
      other.client == client &&
      other.serviceId == serviceId &&
      other.variantId == variantId &&
      other.professionalId == professionalId &&
      other.preferredFrom == preferredFrom &&
      other.preferredTo == preferredTo &&
      other.notes == notes &&
      other.status == status &&
      other.bookedAppointmentId == bookedAppointmentId;

    @override
    int get hashCode =>
        id.hashCode +
        client.hashCode +
        serviceId.hashCode +
        variantId.hashCode +
        professionalId.hashCode +
        preferredFrom.hashCode +
        preferredTo.hashCode +
        notes.hashCode +
        status.hashCode +
        bookedAppointmentId.hashCode;

  factory WaitlistEntryResponse.fromJson(Map<String, dynamic> json) => _$WaitlistEntryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$WaitlistEntryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

