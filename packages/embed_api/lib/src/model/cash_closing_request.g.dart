// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_closing_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashClosingRequest _$CashClosingRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashClosingRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['countedCash']);
      final val = CashClosingRequest(
        countedCash: $checkedConvert('countedCash', (v) => v as num),
        notes: $checkedConvert('notes', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CashClosingRequestToJson(CashClosingRequest instance) =>
    <String, dynamic>{
      'countedCash': instance.countedCash,
      'notes': ?instance.notes,
    };
