// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_printer_setup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TicketPrinterSetup _$TicketPrinterSetupFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TicketPrinterSetup', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['paper', 'printOnCharge']);
      final val = TicketPrinterSetup(
        paper: $checkedConvert(
          'paper',
          (v) => $enumDecode(_$TicketPaperEnumMap, v),
        ),
        host: $checkedConvert('host', (v) => v as String?),
        printOnCharge: $checkedConvert('printOnCharge', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$TicketPrinterSetupToJson(TicketPrinterSetup instance) =>
    <String, dynamic>{
      'paper': _$TicketPaperEnumMap[instance.paper]!,
      'host': ?instance.host,
      'printOnCharge': instance.printOnCharge,
    };

const _$TicketPaperEnumMap = {
  TicketPaper.ROLL_58: 'ROLL_58',
  TicketPaper.ROLL_80: 'ROLL_80',
};
