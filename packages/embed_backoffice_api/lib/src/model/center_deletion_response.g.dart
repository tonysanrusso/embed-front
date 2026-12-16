// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_deletion_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterDeletionResponse _$CenterDeletionResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CenterDeletionResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'centerId',
      'tradeName',
      'clients',
      'appointments',
      'sales',
      'signedDocuments',
      'photos',
      'devices',
      'accounts',
    ],
  );
  final val = CenterDeletionResponse(
    centerId: $checkedConvert('centerId', (v) => v as String),
    tradeName: $checkedConvert('tradeName', (v) => v as String),
    clients: $checkedConvert('clients', (v) => (v as num).toInt()),
    appointments: $checkedConvert('appointments', (v) => (v as num).toInt()),
    sales: $checkedConvert('sales', (v) => (v as num).toInt()),
    signedDocuments: $checkedConvert(
      'signedDocuments',
      (v) => (v as num).toInt(),
    ),
    photos: $checkedConvert('photos', (v) => (v as num).toInt()),
    devices: $checkedConvert('devices', (v) => (v as num).toInt()),
    lastFullExportAt: $checkedConvert(
      'lastFullExportAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    accounts: $checkedConvert(
      'accounts',
      (v) => (v as List<dynamic>)
          .map((e) => CenterDeletionAccount.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CenterDeletionResponseToJson(
  CenterDeletionResponse instance,
) => <String, dynamic>{
  'centerId': instance.centerId,
  'tradeName': instance.tradeName,
  'clients': instance.clients,
  'appointments': instance.appointments,
  'sales': instance.sales,
  'signedDocuments': instance.signedDocuments,
  'photos': instance.photos,
  'devices': instance.devices,
  'lastFullExportAt': ?instance.lastFullExportAt?.toIso8601String(),
  'accounts': instance.accounts.map((e) => e.toJson()).toList(),
};
