// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_cover.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConsentCover _$ConsentCoverFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ConsentCover', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['documentId', 'signedAt', 'validUntil'],
      );
      final val = ConsentCover(
        documentId: $checkedConvert('documentId', (v) => v as String),
        signedAt: $checkedConvert(
          'signedAt',
          (v) => DateTime.parse(v as String),
        ),
        validUntil: $checkedConvert('validUntil', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ConsentCoverToJson(ConsentCover instance) =>
    <String, dynamic>{
      'documentId': instance.documentId,
      'signedAt': instance.signedAt.toIso8601String(),
      'validUntil': instance.validUntil,
    };
