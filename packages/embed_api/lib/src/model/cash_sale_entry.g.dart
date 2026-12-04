// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_sale_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashSaleEntry _$CashSaleEntryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashSaleEntry', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'number',
          'items',
          'walkIn',
          'paymentMethods',
          'soldByName',
          'kind',
          'voided',
          'soldAt',
          'currency',
          'total',
        ],
      );
      final val = CashSaleEntry(
        id: $checkedConvert('id', (v) => v as String),
        number: $checkedConvert('number', (v) => (v as num).toInt()),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        appointmentStartsAt: $checkedConvert(
          'appointmentStartsAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        walkIn: $checkedConvert('walkIn', (v) => v as bool),
        paymentMethods: $checkedConvert(
          'paymentMethods',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        soldByName: $checkedConvert('soldByName', (v) => v as String),
        documentName: $checkedConvert('documentName', (v) => v as String?),
        documentNumber: $checkedConvert('documentNumber', (v) => v as String?),
        kind: $checkedConvert('kind', (v) => $enumDecode(_$SaleKindEnumMap, v)),
        voided: $checkedConvert('voided', (v) => v as bool),
        soldAt: $checkedConvert('soldAt', (v) => DateTime.parse(v as String)),
        clientName: $checkedConvert('clientName', (v) => v as String?),
        currency: $checkedConvert('currency', (v) => v as String),
        total: $checkedConvert('total', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$CashSaleEntryToJson(CashSaleEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'items': instance.items,
      'appointmentStartsAt': ?instance.appointmentStartsAt?.toIso8601String(),
      'walkIn': instance.walkIn,
      'paymentMethods': instance.paymentMethods,
      'soldByName': instance.soldByName,
      'documentName': ?instance.documentName,
      'documentNumber': ?instance.documentNumber,
      'kind': _$SaleKindEnumMap[instance.kind]!,
      'voided': instance.voided,
      'soldAt': instance.soldAt.toIso8601String(),
      'clientName': ?instance.clientName,
      'currency': instance.currency,
      'total': instance.total,
    };

const _$SaleKindEnumMap = {
  SaleKind.APPOINTMENT: 'APPOINTMENT',
  SaleKind.QUICK_SALE: 'QUICK_SALE',
  SaleKind.DEPOSIT: 'DEPOSIT',
};
