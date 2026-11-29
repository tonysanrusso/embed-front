// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinical_access_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClinicalAccessPageResponse _$ClinicalAccessPageResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClinicalAccessPageResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['content', 'page']);
  final val = ClinicalAccessPageResponse(
    content: $checkedConvert(
      'content',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ClinicalAccessResponse.fromJson(e as Map<String, dynamic>),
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

Map<String, dynamic> _$ClinicalAccessPageResponseToJson(
  ClinicalAccessPageResponse instance,
) => <String, dynamic>{
  'content': instance.content.map((e) => e.toJson()).toList(),
  'page': instance.page.toJson(),
};
