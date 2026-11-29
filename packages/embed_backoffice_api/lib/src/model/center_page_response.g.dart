// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterPageResponse _$CenterPageResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterPageResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['content', 'page']);
      final val = CenterPageResponse(
        content: $checkedConvert(
          'content',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    CenterSummaryResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        page: $checkedConvert(
          'page',
          (v) => PageMetadata.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CenterPageResponseToJson(CenterPageResponse instance) =>
    <String, dynamic>{
      'content': instance.content.map((e) => e.toJson()).toList(),
      'page': instance.page.toJson(),
    };
