// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_note_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionNoteRequest _$SessionNoteRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SessionNoteRequest', json, ($checkedConvert) {
      final val = SessionNoteRequest(
        values: $checkedConvert(
          'values',
          (v) => (v as List<dynamic>?)
              ?.map((e) => SessionNoteValue.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        freeText: $checkedConvert('freeText', (v) => v as String?),
        complete: $checkedConvert('complete', (v) => v as bool? ?? true),
      );
      return val;
    });

Map<String, dynamic> _$SessionNoteRequestToJson(SessionNoteRequest instance) =>
    <String, dynamic>{
      'values': ?instance.values?.map((e) => e.toJson()).toList(),
      'freeText': ?instance.freeText,
      'complete': ?instance.complete,
    };
