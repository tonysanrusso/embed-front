// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'undecided_deposit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UndecidedDepositResponse _$UndecidedDepositResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UndecidedDepositResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['deposit', 'clientName', 'appointmentStartsAt'],
  );
  final val = UndecidedDepositResponse(
    deposit: $checkedConvert(
      'deposit',
      (v) => DepositResponse.fromJson(v as Map<String, dynamic>),
    ),
    clientName: $checkedConvert('clientName', (v) => v as String),
    appointmentStartsAt: $checkedConvert(
      'appointmentStartsAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$UndecidedDepositResponseToJson(
  UndecidedDepositResponse instance,
) => <String, dynamic>{
  'deposit': instance.deposit.toJson(),
  'clientName': instance.clientName,
  'appointmentStartsAt': instance.appointmentStartsAt.toIso8601String(),
};
