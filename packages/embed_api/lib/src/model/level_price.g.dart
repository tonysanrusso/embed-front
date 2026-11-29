// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_price.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LevelPrice _$LevelPriceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LevelPrice', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['levelId', 'price']);
      final val = LevelPrice(
        levelId: $checkedConvert('levelId', (v) => v as String),
        price: $checkedConvert('price', (v) => v as num),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num?)?.toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LevelPriceToJson(LevelPrice instance) =>
    <String, dynamic>{
      'levelId': instance.levelId,
      'price': instance.price,
      'durationMinutes': ?instance.durationMinutes,
    };
