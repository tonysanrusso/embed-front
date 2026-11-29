//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/photo_moment.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_photo_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionPhotoResponse {
  /// Returns a new [SessionPhotoResponse] instance.
  SessionPhotoResponse({

    required  this.id,

    required  this.clientId,

    required  this.appointmentId,

    required  this.lineId,

    required  this.moment,

    required  this.contentType,

    required  this.takenAt,

    required  this.takenBy,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



  @JsonKey(
    
    name: r'moment',
    required: true,
    includeIfNull: false,
  )


  final PhotoMoment moment;



  @JsonKey(
    
    name: r'contentType',
    required: true,
    includeIfNull: false,
  )


  final String contentType;



  @JsonKey(
    
    name: r'takenAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime takenAt;



  @JsonKey(
    
    name: r'takenBy',
    required: true,
    includeIfNull: false,
  )


  final String takenBy;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionPhotoResponse &&
      other.id == id &&
      other.clientId == clientId &&
      other.appointmentId == appointmentId &&
      other.lineId == lineId &&
      other.moment == moment &&
      other.contentType == contentType &&
      other.takenAt == takenAt &&
      other.takenBy == takenBy;

    @override
    int get hashCode =>
        id.hashCode +
        clientId.hashCode +
        appointmentId.hashCode +
        lineId.hashCode +
        moment.hashCode +
        contentType.hashCode +
        takenAt.hashCode +
        takenBy.hashCode;

  factory SessionPhotoResponse.fromJson(Map<String, dynamic> json) => _$SessionPhotoResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SessionPhotoResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

