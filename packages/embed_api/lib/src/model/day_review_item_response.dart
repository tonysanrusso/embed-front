//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/day_review_pending.dart';
import 'package:json_annotation/json_annotation.dart';

part 'day_review_item_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DayReviewItemResponse {
  /// Returns a new [DayReviewItemResponse] instance.
  DayReviewItemResponse({

    required  this.appointmentId,

    required  this.startsAt,

    required  this.clientId,

    required  this.clientName,

    required  this.phone,

    required  this.services,

    required  this.pending,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'clientName',
    required: true,
    includeIfNull: false,
  )


  final String clientName;



  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'services',
    required: true,
    includeIfNull: false,
  )


  final List<String> services;



      /// Lo que se puede adelantar antes de que llegue. Nunca vacio.
  @JsonKey(
    
    name: r'pending',
    required: true,
    includeIfNull: false,
  )


  final List<DayReviewPending> pending;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DayReviewItemResponse &&
      other.appointmentId == appointmentId &&
      other.startsAt == startsAt &&
      other.clientId == clientId &&
      other.clientName == clientName &&
      other.phone == phone &&
      other.services == services &&
      other.pending == pending;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        startsAt.hashCode +
        clientId.hashCode +
        clientName.hashCode +
        phone.hashCode +
        services.hashCode +
        pending.hashCode;

  factory DayReviewItemResponse.fromJson(Map<String, dynamic> json) => _$DayReviewItemResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DayReviewItemResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

