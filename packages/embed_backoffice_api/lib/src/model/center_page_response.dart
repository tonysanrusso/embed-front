//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_summary_response.dart';
import 'package:embed_backoffice_api/src/model/page_metadata.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_page_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterPageResponse {
  /// Returns a new [CenterPageResponse] instance.
  CenterPageResponse({

    required  this.content,

    required  this.page,
  });

  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final List<CenterSummaryResponse> content;



  @JsonKey(
    
    name: r'page',
    required: true,
    includeIfNull: false,
  )


  final PageMetadata page;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterPageResponse &&
      other.content == content &&
      other.page == page;

    @override
    int get hashCode =>
        content.hashCode +
        page.hashCode;

  factory CenterPageResponse.fromJson(Map<String, dynamic> json) => _$CenterPageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CenterPageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

