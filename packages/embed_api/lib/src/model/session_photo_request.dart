//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/photo_moment.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_photo_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionPhotoRequest {
  /// Returns a new [SessionPhotoRequest] instance.
  SessionPhotoRequest({

    required  this.moment,

    required  this.content,
  });

  @JsonKey(
    
    name: r'moment',
    required: true,
    includeIfNull: false,
  )


  final PhotoMoment moment;



      /// La foto, en PNG o JPEG
  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final String content;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionPhotoRequest &&
      other.moment == moment &&
      other.content == content;

    @override
    int get hashCode =>
        moment.hashCode +
        content.hashCode;

  factory SessionPhotoRequest.fromJson(Map<String, dynamic> json) => _$SessionPhotoRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SessionPhotoRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

