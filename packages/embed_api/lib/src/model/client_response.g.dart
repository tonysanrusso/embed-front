// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientResponse _$ClientResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'registrationLevel',
          'status',
          'tags',
          'fiscalData',
          'createdAt',
        ],
      );
      final val = ClientResponse(
        id: $checkedConvert('id', (v) => v as String),
        registrationLevel: $checkedConvert(
          'registrationLevel',
          (v) => $enumDecode(_$ClientRegistrationLevelEnumMap, v),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$ClientStatusEnumMap, v),
        ),
        fullName: $checkedConvert('fullName', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String?),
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
        tags: $checkedConvert(
          'tags',
          (v) => (v as List<dynamic>)
              .map((e) => ClientTagResponse.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        fiscalData: $checkedConvert(
          'fiscalData',
          (v) => (v as List<dynamic>)
              .map((e) => ClientFiscalData.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ClientResponseToJson(ClientResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'registrationLevel':
          _$ClientRegistrationLevelEnumMap[instance.registrationLevel]!,
      'status': _$ClientStatusEnumMap[instance.status]!,
      'fullName': ?instance.fullName,
      'phone': ?instance.phone,
      'email': ?instance.email,
      'identityDocumentType': ?instance.identityDocumentType,
      'identityDocumentNumber': ?instance.identityDocumentNumber,
      'birthDate': ?instance.birthDate,
      'internalNotes': ?instance.internalNotes,
      'tags': instance.tags.map((e) => e.toJson()).toList(),
      'fiscalData': instance.fiscalData.map((e) => e.toJson()).toList(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$ClientRegistrationLevelEnumMap = {
  ClientRegistrationLevel.BASIC: 'BASIC',
  ClientRegistrationLevel.FULL: 'FULL',
};

const _$ClientStatusEnumMap = {
  ClientStatus.ACTIVE: 'ACTIVE',
  ClientStatus.MERGED: 'MERGED',
  ClientStatus.ANONYMIZED: 'ANONYMIZED',
};
