//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/activity_response.dart';
import 'package:embed_api/src/model/page_metadata.dart';
import 'package:json_annotation/json_annotation.dart';

part 'activity_page_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActivityPageResponse {
  /// Returns a new [ActivityPageResponse] instance.
  ActivityPageResponse({

    required  this.content,

    required  this.page,
  });

  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final List<ActivityResponse> content;



  @JsonKey(
    
    name: r'page',
    required: true,
    includeIfNull: false,
  )


  final PageMetadata page;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActivityPageResponse &&
      other.content == content &&
      other.page == page;

    @override
    int get hashCode =>
        content.hashCode +
        page.hashCode;

  factory ActivityPageResponse.fromJson(Map<String, dynamic> json) => _$ActivityPageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ActivityPageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

