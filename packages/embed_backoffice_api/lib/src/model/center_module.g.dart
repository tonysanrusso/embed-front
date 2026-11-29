// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_module.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterModule _$CenterModuleFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterModule', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['module', 'enabled']);
      final val = CenterModule(
        module: $checkedConvert(
          'module',
          (v) => $enumDecode(_$CenterModuleCodeEnumMap, v),
        ),
        enabled: $checkedConvert('enabled', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CenterModuleToJson(CenterModule instance) =>
    <String, dynamic>{
      'module': _$CenterModuleCodeEnumMap[instance.module]!,
      'enabled': instance.enabled,
    };

const _$CenterModuleCodeEnumMap = {
  CenterModuleCode.CLINICAL_RECORD: 'CLINICAL_RECORD',
  CenterModuleCode.CLINICAL_PHOTOS: 'CLINICAL_PHOTOS',
  CenterModuleCode.MANAGED_BILLING: 'MANAGED_BILLING',
};
