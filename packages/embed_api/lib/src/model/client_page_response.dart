//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_summary_response.dart';
import 'package:embed_api/src/model/page_metadata.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_page_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientPageResponse {
  /// Returns a new [ClientPageResponse] instance.
  ClientPageResponse({

    required  this.content,

    required  this.page,
  });

  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final List<ClientSummaryResponse> content;



  @JsonKey(
    
    name: r'page',
    required: true,
    includeIfNull: false,
  )


  final PageMetadata page;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientPageResponse &&
      other.content == content &&
      other.page == page;

    @override
    int get hashCode =>
        content.hashCode +
        page.hashCode;

  factory ClientPageResponse.fromJson(Map<String, dynamic> json) => _$ClientPageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientPageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

