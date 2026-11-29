//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'center_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterUpdateRequest {
  /// Returns a new [CenterUpdateRequest] instance.
  CenterUpdateRequest({

    required  this.tradeName,

    required  this.ownerName,

    required  this.ownerEmail,

     this.ownerPhone,

     this.trialEndsOn,

     this.paidUntil,

     this.internalNotes,
  });

  @JsonKey(
    
    name: r'tradeName',
    required: true,
    includeIfNull: false,
  )


  final String tradeName;



  @JsonKey(
    
    name: r'ownerName',
    required: true,
    includeIfNull: false,
  )


  final String ownerName;



  @JsonKey(
    
    name: r'ownerEmail',
    required: true,
    includeIfNull: false,
  )


  final String ownerEmail;



  @JsonKey(
    
    name: r'ownerPhone',
    required: false,
    includeIfNull: false,
  )


  final String? ownerPhone;



      /// Obligatoria mientras el centro este en prueba
  @JsonKey(
    
    name: r'trialEndsOn',
    required: false,
    includeIfNull: false,
  )


  final String? trialEndsOn;



      /// Informativo
  @JsonKey(
    
    name: r'paidUntil',
    required: false,
    includeIfNull: false,
  )


  final String? paidUntil;



  @JsonKey(
    
    name: r'internalNotes',
    required: false,
    includeIfNull: false,
  )


  final String? internalNotes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterUpdateRequest &&
      other.tradeName == tradeName &&
      other.ownerName == ownerName &&
      other.ownerEmail == ownerEmail &&
      other.ownerPhone == ownerPhone &&
      other.trialEndsOn == trialEndsOn &&
      other.paidUntil == paidUntil &&
      other.internalNotes == internalNotes;

    @override
    int get hashCode =>
        tradeName.hashCode +
        ownerName.hashCode +
        ownerEmail.hashCode +
        ownerPhone.hashCode +
        trialEndsOn.hashCode +
        paidUntil.hashCode +
        internalNotes.hashCode;

  factory CenterUpdateRequest.fromJson(Map<String, dynamic> json) => _$CenterUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CenterUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

