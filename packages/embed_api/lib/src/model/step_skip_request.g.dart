// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'step_skip_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StepSkipRequest _$StepSkipRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StepSkipRequest', json, ($checkedConvert) {
      final val = StepSkipRequest(
        reasonId: $checkedConvert('reasonId', (v) => v as String?),
        reasonText: $checkedConvert('reasonText', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$StepSkipRequestToJson(StepSkipRequest instance) =>
    <String, dynamic>{
      'reasonId': ?instance.reasonId,
      'reasonText': ?instance.reasonText,
    };
