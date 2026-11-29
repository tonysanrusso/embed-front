// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActivityPageResponse _$ActivityPageResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ActivityPageResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['content', 'page']);
  final val = ActivityPageResponse(
    content: $checkedConvert(
      'content',
      (v) => (v as List<dynamic>)
          .map((e) => ActivityResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    page: $checkedConvert(
      'page',
      (v) => PageMetadata.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ActivityPageResponseToJson(
  ActivityPageResponse instance,
) => <String, dynamic>{
  'content': instance.content.map((e) => e.toJson()).toList(),
  'page': instance.page.toJson(),
};
