// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'professional_price.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfessionalPrice _$ProfessionalPriceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProfessionalPrice', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['employeeId', 'price']);
      final val = ProfessionalPrice(
        employeeId: $checkedConvert('employeeId', (v) => v as String),
        price: $checkedConvert('price', (v) => v as num),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num?)?.toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ProfessionalPriceToJson(ProfessionalPrice instance) =>
    <String, dynamic>{
      'employeeId': instance.employeeId,
      'price': instance.price,
      'durationMinutes': ?instance.durationMinutes,
    };
