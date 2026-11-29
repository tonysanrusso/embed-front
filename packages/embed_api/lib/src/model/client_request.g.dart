// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientRequest _$ClientRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['fullName', 'phone']);
      final val = ClientRequest(
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String?),
        identityDocumentType: $checkedConvert(
          'identityDocumentType',
          (v) => v as String?,
        ),
        identityDocumentNumber: $checkedConvert(
          'identityDocumentNumber',
          (v) => v as String?,
        ),
        birthDate: $checkedConvert('birthDate', (v) => v as String?),
        internalNotes: $checkedConvert('internalNotes', (v) => v as String?),
        tagIds: $checkedConvert(
          'tagIds',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toSet(),
        ),
        fiscalData: $checkedConvert(
          'fiscalData',
          (v) => (v as List<dynamic>?)
              ?.map((e) => ClientFiscalData.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ClientRequestToJson(ClientRequest instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'phone': instance.phone,
      'email': ?instance.email,
      'identityDocumentType': ?instance.identityDocumentType,
      'identityDocumentNumber': ?instance.identityDocumentNumber,
      'birthDate': ?instance.birthDate,
      'internalNotes': ?instance.internalNotes,
      'tagIds': ?instance.tagIds?.toList(),
      'fiscalData': ?instance.fiscalData?.map((e) => e.toJson()).toList(),
    };
