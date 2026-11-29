// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_modules_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterModulesUpdateRequest _$CenterModulesUpdateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CenterModulesUpdateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['modules']);
  final val = CenterModulesUpdateRequest(
    modules: $checkedConvert(
      'modules',
      (v) => (v as List<dynamic>)
          .map((e) => CenterModule.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CenterModulesUpdateRequestToJson(
  CenterModulesUpdateRequest instance,
) => <String, dynamic>{
  'modules': instance.modules.map((e) => e.toJson()).toList(),
};
