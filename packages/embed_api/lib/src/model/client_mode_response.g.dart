// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_mode_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientModeResponse _$ClientModeResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClientModeResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'appointmentId',
          'clientName',
          'minor',
          'consents',
        ],
      );
      final val = ClientModeResponse(
        appointmentId: $checkedConvert('appointmentId', (v) => v as String),
        clientName: $checkedConvert('clientName', (v) => v as String),
        minor: $checkedConvert('minor', (v) => v as bool),
        questionnaire: $checkedConvert(
          'questionnaire',
          (v) => v == null
              ? null
              : QuestionnaireForm.fromJson(v as Map<String, dynamic>),
        ),
        consents: $checkedConvert(
          'consents',
          (v) => (v as List<dynamic>)
              .map((e) => ConsentForm.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ClientModeResponseToJson(ClientModeResponse instance) =>
    <String, dynamic>{
      'appointmentId': instance.appointmentId,
      'clientName': instance.clientName,
      'minor': instance.minor,
      'questionnaire': ?instance.questionnaire?.toJson(),
      'consents': instance.consents.map((e) => e.toJson()).toList(),
    };
