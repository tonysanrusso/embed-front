// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_service_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseServiceResponse _$BaseServiceResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BaseServiceResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'catalogName',
          'categoryName',
          'name',
          'durationMinutes',
        ],
      );
      final val = BaseServiceResponse(
        id: $checkedConvert('id', (v) => v as String),
        catalogName: $checkedConvert('catalogName', (v) => v as String),
        categoryName: $checkedConvert('categoryName', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BaseServiceResponseToJson(
  BaseServiceResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'catalogName': instance.catalogName,
  'categoryName': instance.categoryName,
  'name': instance.name,
  'durationMinutes': instance.durationMinutes,
};
