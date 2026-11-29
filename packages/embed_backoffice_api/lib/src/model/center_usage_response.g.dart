// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_usage_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterUsageResponse _$CenterUsageResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CenterUsageResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'centerId',
      'users',
      'activeDevices',
      'monthStart',
      'appointments',
      'sales',
      'salesAmount',
      'currency',
    ],
  );
  final val = CenterUsageResponse(
    centerId: $checkedConvert('centerId', (v) => v as String),
    users: $checkedConvert('users', (v) => (v as num).toInt()),
    activeDevices: $checkedConvert('activeDevices', (v) => (v as num).toInt()),
    monthStart: $checkedConvert('monthStart', (v) => v as String),
    appointments: $checkedConvert('appointments', (v) => (v as num).toInt()),
    sales: $checkedConvert('sales', (v) => (v as num).toInt()),
    salesAmount: $checkedConvert('salesAmount', (v) => v as num),
    currency: $checkedConvert('currency', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CenterUsageResponseToJson(
  CenterUsageResponse instance,
) => <String, dynamic>{
  'centerId': instance.centerId,
  'users': instance.users,
  'activeDevices': instance.activeDevices,
  'monthStart': instance.monthStart,
  'appointments': instance.appointments,
  'sales': instance.sales,
  'salesAmount': instance.salesAmount,
  'currency': instance.currency,
};
