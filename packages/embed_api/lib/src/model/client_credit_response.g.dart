// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_credit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientCreditResponse _$ClientCreditResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientCreditResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['clientId', 'balance', 'movements']);
  final val = ClientCreditResponse(
    clientId: $checkedConvert('clientId', (v) => v as String),
    balance: $checkedConvert('balance', (v) => v as num),
    movements: $checkedConvert(
      'movements',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CreditMovementResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientCreditResponseToJson(
  ClientCreditResponse instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'balance': instance.balance,
  'movements': instance.movements.map((e) => e.toJson()).toList(),
};
