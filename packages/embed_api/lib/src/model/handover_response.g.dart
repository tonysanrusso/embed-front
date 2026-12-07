// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handover_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HandoverResponse _$HandoverResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HandoverResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['moved', 'left']);
      final val = HandoverResponse(
        moved: $checkedConvert('moved', (v) => (v as num).toInt()),
        left: $checkedConvert(
          'left',
          (v) => (v as List<dynamic>)
              .map(
                (e) => HandoverLeftResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HandoverResponseToJson(HandoverResponse instance) =>
    <String, dynamic>{
      'moved': instance.moved,
      'left': instance.left.map((e) => e.toJson()).toList(),
    };
