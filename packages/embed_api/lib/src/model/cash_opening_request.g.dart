// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_opening_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashOpeningRequest _$CashOpeningRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashOpeningRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['openingFloat']);
      final val = CashOpeningRequest(
        openingFloat: $checkedConvert('openingFloat', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$CashOpeningRequestToJson(CashOpeningRequest instance) =>
    <String, dynamic>{'openingFloat': instance.openingFloat};
