// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_type_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterTypeRequest _$CenterTypeRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterTypeRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = CenterTypeRequest(
        modules: $checkedConvert(
          'modules',
          (v) => (v as List<dynamic>?)
              ?.map((e) => $enumDecode(_$CenterModuleCodeEnumMap, e))
              .toList(),
        ),
        name: $checkedConvert('name', (v) => v as String),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num?)?.toInt()),
        active: $checkedConvert('active', (v) => v as bool? ?? true),
      );
      return val;
    });

Map<String, dynamic> _$CenterTypeRequestToJson(CenterTypeRequest instance) =>
    <String, dynamic>{
      'modules': ?instance.modules
          ?.map((e) => _$CenterModuleCodeEnumMap[e]!)
          .toList(),
      'name': instance.name,
      'sortOrder': ?instance.sortOrder,
      'active': ?instance.active,
    };

const _$CenterModuleCodeEnumMap = {
  CenterModuleCode.CLINICAL_RECORD: 'CLINICAL_RECORD',
  CenterModuleCode.CLINICAL_PHOTOS: 'CLINICAL_PHOTOS',
  CenterModuleCode.MANAGED_BILLING: 'MANAGED_BILLING',
};
