// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_logo_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterLogoRequest _$CenterLogoRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterLogoRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['image']);
      final val = CenterLogoRequest(
        image: $checkedConvert('image', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CenterLogoRequestToJson(CenterLogoRequest instance) =>
    <String, dynamic>{'image': instance.image};
