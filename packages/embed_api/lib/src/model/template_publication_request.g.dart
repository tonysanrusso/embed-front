// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_publication_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplatePublicationRequest _$TemplatePublicationRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplatePublicationRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['validated']);
  final val = TemplatePublicationRequest(
    validated: $checkedConvert('validated', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$TemplatePublicationRequestToJson(
  TemplatePublicationRequest instance,
) => <String, dynamic>{'validated': instance.validated};
