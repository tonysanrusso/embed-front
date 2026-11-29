// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_type_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterTypeResponse _$CenterTypeResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterTypeResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['modules', 'code', 'name', 'sortOrder', 'active'],
      );
      final val = CenterTypeResponse(
        modules: $checkedConvert(
          'modules',
          (v) => (v as List<dynamic>)
              .map((e) => $enumDecode(_$CenterModuleCodeEnumMap, e))
              .toList(),
        ),
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CenterTypeResponseToJson(CenterTypeResponse instance) =>
    <String, dynamic>{
      'modules': instance.modules
          .map((e) => _$CenterModuleCodeEnumMap[e]!)
          .toList(),
      'code': instance.code,
      'name': instance.name,
      'sortOrder': instance.sortOrder,
      'active': instance.active,
    };

const _$CenterModuleCodeEnumMap = {
  CenterModuleCode.CLINICAL_RECORD: 'CLINICAL_RECORD',
  CenterModuleCode.CLINICAL_PHOTOS: 'CLINICAL_PHOTOS',
  CenterModuleCode.MANAGED_BILLING: 'MANAGED_BILLING',
};
