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
    requiredKeys: const [
      'deposit',
      'clientName',
      'appointmentStartsAt',
      'appointmentEnding',
    ],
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
    appointmentEnding: $checkedConvert(
      'appointmentEnding',
      (v) => $enumDecode(_$DepositAppointmentEndingEnumMap, v),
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
  'appointmentEnding':
      _$DepositAppointmentEndingEnumMap[instance.appointmentEnding]!,
};

const _$DepositAppointmentEndingEnumMap = {
  DepositAppointmentEnding.CANCELLED_BY_CLIENT: 'CANCELLED_BY_CLIENT',
  DepositAppointmentEnding.CANCELLED_BY_CENTER: 'CANCELLED_BY_CENTER',
  DepositAppointmentEnding.NO_SHOW: 'NO_SHOW',
  DepositAppointmentEnding.NOT_PERFORMED: 'NOT_PERFORMED',
};
