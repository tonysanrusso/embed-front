// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guardian_signature.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GuardianSignature _$GuardianSignatureFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GuardianSignature', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'document']);
      final val = GuardianSignature(
        name: $checkedConvert('name', (v) => v as String),
        document: $checkedConvert('document', (v) => v as String),
        signature: $checkedConvert('signature', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$GuardianSignatureToJson(GuardianSignature instance) =>
    <String, dynamic>{
      'name': instance.name,
      'document': instance.document,
      'signature': ?instance.signature,
    };
