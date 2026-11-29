// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_status_change_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterStatusChangeRequest _$CenterStatusChangeRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CenterStatusChangeRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['status']);
  final val = CenterStatusChangeRequest(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CenterStatusEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$CenterStatusChangeRequestToJson(
  CenterStatusChangeRequest instance,
) => <String, dynamic>{'status': _$CenterStatusEnumMap[instance.status]!};

const _$CenterStatusEnumMap = {
  CenterStatus.TRIAL: 'TRIAL',
  CenterStatus.ACTIVE: 'ACTIVE',
  CenterStatus.SUSPENDED: 'SUSPENDED',
  CenterStatus.BLOCKED: 'BLOCKED',
};
