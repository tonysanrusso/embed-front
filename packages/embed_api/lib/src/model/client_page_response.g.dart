// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientPageResponse _$ClientPageResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientPageResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['content', 'page']);
      final val = ClientPageResponse(
        content: $checkedConvert(
          'content',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    ClientSummaryResponse.fromJson(e as Map<String, dynamic>),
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

Map<String, dynamic> _$ClientPageResponseToJson(ClientPageResponse instance) =>
    <String, dynamic>{
      'content': instance.content.map((e) => e.toJson()).toList(),
      'page': instance.page.toJson(),
    };
