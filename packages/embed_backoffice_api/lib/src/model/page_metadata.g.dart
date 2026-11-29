// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PageMetadata _$PageMetadataFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PageMetadata', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['number', 'size', 'totalElements', 'totalPages'],
      );
      final val = PageMetadata(
        number: $checkedConvert('number', (v) => (v as num).toInt()),
        size: $checkedConvert('size', (v) => (v as num).toInt()),
        totalElements: $checkedConvert(
          'totalElements',
          (v) => (v as num).toInt(),
        ),
        totalPages: $checkedConvert('totalPages', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$PageMetadataToJson(PageMetadata instance) =>
    <String, dynamic>{
      'number': instance.number,
      'size': instance.size,
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
    };
