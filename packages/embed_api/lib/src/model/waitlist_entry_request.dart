//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'waitlist_entry_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WaitlistEntryRequest {
  /// Returns a new [WaitlistEntryRequest] instance.
  WaitlistEntryRequest({

    required  this.clientId,

    required  this.serviceId,

     this.variantId,

     this.professionalId,

    required  this.preferredFrom,

    required  this.preferredTo,

     this.notes,
  });

  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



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



      /// Preferencia de profesional. Si falta, vale cualquiera.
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



      /// Igual o posterior a preferredFrom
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





    @override
    bool operator ==(Object other) => identical(this, other) || other is WaitlistEntryRequest &&
      other.clientId == clientId &&
      other.serviceId == serviceId &&
      other.variantId == variantId &&
      other.professionalId == professionalId &&
      other.preferredFrom == preferredFrom &&
      other.preferredTo == preferredTo &&
      other.notes == notes;

    @override
    int get hashCode =>
        clientId.hashCode +
        serviceId.hashCode +
        variantId.hashCode +
        professionalId.hashCode +
        preferredFrom.hashCode +
        preferredTo.hashCode +
        notes.hashCode;

  factory WaitlistEntryRequest.fromJson(Map<String, dynamic> json) => _$WaitlistEntryRequestFromJson(json);

  Map<String, dynamic> toJson() => _$WaitlistEntryRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

