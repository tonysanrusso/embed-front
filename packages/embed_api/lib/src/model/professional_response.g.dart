// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'professional_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfessionalResponse _$ProfessionalResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProfessionalResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'fullName']);
  final val = ProfessionalResponse(
    id: $checkedConvert('id', (v) => v as String),
    fullName: $checkedConvert('fullName', (v) => v as String),
    color: $checkedConvert('color', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ProfessionalResponseToJson(
  ProfessionalResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'color': ?instance.color,
};
