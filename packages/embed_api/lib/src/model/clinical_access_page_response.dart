//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/clinical_access_response.dart';
import 'package:embed_api/src/model/page_metadata.dart';
import 'package:json_annotation/json_annotation.dart';

part 'clinical_access_page_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClinicalAccessPageResponse {
  /// Returns a new [ClinicalAccessPageResponse] instance.
  ClinicalAccessPageResponse({

    required  this.content,

    required  this.page,
  });

  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final List<ClinicalAccessResponse> content;



  @JsonKey(
    
    name: r'page',
    required: true,
    includeIfNull: false,
  )


  final PageMetadata page;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClinicalAccessPageResponse &&
      other.content == content &&
      other.page == page;

    @override
    int get hashCode =>
        content.hashCode +
        page.hashCode;

  factory ClinicalAccessPageResponse.fromJson(Map<String, dynamic> json) => _$ClinicalAccessPageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClinicalAccessPageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

