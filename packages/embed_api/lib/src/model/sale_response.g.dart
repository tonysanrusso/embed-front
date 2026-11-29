// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleResponse _$SaleResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'kind',
          'status',
          'currency',
          'cashSessionId',
          'lines',
          'discountTotal',
          'discountPercent',
          'needsApproval',
          'taxBase',
          'taxAmount',
          'total',
          'depositApplied',
          'creditApplied',
          'balanceDue',
          'availableCredit',
          'changeGiven',
          'payments',
          'documents',
        ],
      );
      final val = SaleResponse(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert('kind', (v) => $enumDecode(_$SaleKindEnumMap, v)),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$SaleStatusEnumMap, v),
        ),
        number: $checkedConvert('number', (v) => (v as num?)?.toInt()),
        currency: $checkedConvert('currency', (v) => v as String),
        client: $checkedConvert(
          'client',
          (v) =>
              v == null ? null : SaleClient.fromJson(v as Map<String, dynamic>),
        ),
        appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
        cashSessionId: $checkedConvert('cashSessionId', (v) => v as String),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map((e) => SaleLineResponse.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        discount: $checkedConvert(
          'discount',
          (v) =>
              v == null ? null : Discount.fromJson(v as Map<String, dynamic>),
        ),
        discountTotal: $checkedConvert('discountTotal', (v) => v as num),
        discountPercent: $checkedConvert('discountPercent', (v) => v as num),
        discountApprovedBy: $checkedConvert(
          'discountApprovedBy',
          (v) => v as String?,
        ),
        needsApproval: $checkedConvert('needsApproval', (v) => v as bool),
        taxBase: $checkedConvert('taxBase', (v) => v as num),
        taxAmount: $checkedConvert('taxAmount', (v) => v as num),
        total: $checkedConvert('total', (v) => v as num),
        depositApplied: $checkedConvert('depositApplied', (v) => v as num),
        creditApplied: $checkedConvert('creditApplied', (v) => v as num),
        balanceDue: $checkedConvert('balanceDue', (v) => v as num),
        availableCredit: $checkedConvert('availableCredit', (v) => v as num),
        changeGiven: $checkedConvert('changeGiven', (v) => v as num),
        notes: $checkedConvert('notes', (v) => v as String?),
        soldBy: $checkedConvert('soldBy', (v) => v as String?),
        soldAt: $checkedConvert(
          'soldAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        voidedBy: $checkedConvert('voidedBy', (v) => v as String?),
        voidedAt: $checkedConvert(
          'voidedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        voidReason: $checkedConvert('voidReason', (v) => v as String?),
        payments: $checkedConvert(
          'payments',
          (v) => (v as List<dynamic>)
              .map(
                (e) => SalePaymentResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        documents: $checkedConvert(
          'documents',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    FiscalDocumentResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SaleResponseToJson(SaleResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$SaleKindEnumMap[instance.kind]!,
      'status': _$SaleStatusEnumMap[instance.status]!,
      'number': ?instance.number,
      'currency': instance.currency,
      'client': ?instance.client?.toJson(),
      'appointmentId': ?instance.appointmentId,
      'cashSessionId': instance.cashSessionId,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'discount': ?instance.discount?.toJson(),
      'discountTotal': instance.discountTotal,
      'discountPercent': instance.discountPercent,
      'discountApprovedBy': ?instance.discountApprovedBy,
      'needsApproval': instance.needsApproval,
      'taxBase': instance.taxBase,
      'taxAmount': instance.taxAmount,
      'total': instance.total,
      'depositApplied': instance.depositApplied,
      'creditApplied': instance.creditApplied,
      'balanceDue': instance.balanceDue,
      'availableCredit': instance.availableCredit,
      'changeGiven': instance.changeGiven,
      'notes': ?instance.notes,
      'soldBy': ?instance.soldBy,
      'soldAt': ?instance.soldAt?.toIso8601String(),
      'voidedBy': ?instance.voidedBy,
      'voidedAt': ?instance.voidedAt?.toIso8601String(),
      'voidReason': ?instance.voidReason,
      'payments': instance.payments.map((e) => e.toJson()).toList(),
      'documents': instance.documents.map((e) => e.toJson()).toList(),
    };

const _$SaleKindEnumMap = {
  SaleKind.APPOINTMENT: 'APPOINTMENT',
  SaleKind.QUICK_SALE: 'QUICK_SALE',
  SaleKind.DEPOSIT: 'DEPOSIT',
};

const _$SaleStatusEnumMap = {
  SaleStatus.OPEN: 'OPEN',
  SaleStatus.COMPLETED: 'COMPLETED',
  SaleStatus.VOIDED: 'VOIDED',
};
