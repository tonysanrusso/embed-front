//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_summary_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterSummaryResponse {
  /// Returns a new [CenterSummaryResponse] instance.
  CenterSummaryResponse({

    required  this.id,

    required  this.tradeName,

    required  this.countryCode,

    required  this.status,

     this.trialEndsOn,

     this.paidUntil,

     this.ownerName,

    required  this.ownerEmail,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'tradeName',
    required: true,
    includeIfNull: false,
  )


  final String tradeName;



  @JsonKey(
    
    name: r'countryCode',
    required: true,
    includeIfNull: false,
  )


  final String countryCode;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final CenterStatus status;



  @JsonKey(
    
    name: r'trialEndsOn',
    required: false,
    includeIfNull: false,
  )


  final String? trialEndsOn;



  @JsonKey(
    
    name: r'paidUntil',
    required: false,
    includeIfNull: false,
  )


  final String? paidUntil;



  @JsonKey(
    
    name: r'ownerName',
    required: false,
    includeIfNull: false,
  )


  final String? ownerName;



  @JsonKey(
    
    name: r'ownerEmail',
    required: true,
    includeIfNull: false,
  )


  final String ownerEmail;



      /// Fecha de alta
  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterSummaryResponse &&
      other.id == id &&
      other.tradeName == tradeName &&
      other.countryCode == countryCode &&
      other.status == status &&
      other.trialEndsOn == trialEndsOn &&
      other.paidUntil == paidUntil &&
      other.ownerName == ownerName &&
      other.ownerEmail == ownerEmail &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        tradeName.hashCode +
        countryCode.hashCode +
        status.hashCode +
        trialEndsOn.hashCode +
        paidUntil.hashCode +
        ownerName.hashCode +
        ownerEmail.hashCode +
        createdAt.hashCode;

  factory CenterSummaryResponse.fromJson(Map<String, dynamic> json) => _$CenterSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CenterSummaryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

