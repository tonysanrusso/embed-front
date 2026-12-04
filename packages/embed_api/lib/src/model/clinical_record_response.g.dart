// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinical_record_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClinicalRecordResponse _$ClinicalRecordResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClinicalRecordResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'clientId',
      'alerts',
      'questionnaire',
      'visitAnswers',
      'allergyTests',
      'notes',
      'photos',
    ],
  );
  final val = ClinicalRecordResponse(
    clientId: $checkedConvert('clientId', (v) => v as String),
    alerts: $checkedConvert(
      'alerts',
      (v) => (v as List<dynamic>)
          .map((e) => ClientAlertResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    questionnaire: $checkedConvert(
      'questionnaire',
      (v) => ClinicalQuestionnaire.fromJson(v as Map<String, dynamic>),
    ),
    visitAnswers: $checkedConvert(
      'visitAnswers',
      (v) => (v as List<dynamic>)
          .map((e) => VisitAnswersResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    allergyTests: $checkedConvert(
      'allergyTests',
      (v) => (v as List<dynamic>)
          .map((e) => AllergyTestResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    notes: $checkedConvert(
      'notes',
      (v) => (v as List<dynamic>)
          .map((e) => SessionNoteResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    photos: $checkedConvert(
      'photos',
      (v) => (v as List<dynamic>)
          .map((e) => SessionPhotoResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClinicalRecordResponseToJson(
  ClinicalRecordResponse instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'alerts': instance.alerts.map((e) => e.toJson()).toList(),
  'questionnaire': instance.questionnaire.toJson(),
  'visitAnswers': instance.visitAnswers.map((e) => e.toJson()).toList(),
  'allergyTests': instance.allergyTests.map((e) => e.toJson()).toList(),
  'notes': instance.notes.map((e) => e.toJson()).toList(),
  'photos': instance.photos.map((e) => e.toJson()).toList(),
};
