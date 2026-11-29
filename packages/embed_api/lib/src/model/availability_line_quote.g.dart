// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability_line_quote.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AvailabilityLineQuote _$AvailabilityLineQuoteFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AvailabilityLineQuote', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['price', 'durationMinutes']);
  final val = AvailabilityLineQuote(
    price: $checkedConvert('price', (v) => v as num),
    durationMinutes: $checkedConvert(
      'durationMinutes',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AvailabilityLineQuoteToJson(
  AvailabilityLineQuote instance,
) => <String, dynamic>{
  'price': instance.price,
  'durationMinutes': instance.durationMinutes,
};
