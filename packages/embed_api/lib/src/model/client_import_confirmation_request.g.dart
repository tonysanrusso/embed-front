// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_import_confirmation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientImportConfirmationRequest _$ClientImportConfirmationRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientImportConfirmationRequest', json, ($checkedConvert) {
  final val = ClientImportConfirmationRequest(
    includeDuplicates: $checkedConvert(
      'includeDuplicates',
      (v) => v as bool? ?? false,
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientImportConfirmationRequestToJson(
  ClientImportConfirmationRequest instance,
) => <String, dynamic>{'includeDuplicates': ?instance.includeDuplicates};
