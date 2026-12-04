import '../../../../core/ui/amount_text.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/catalog.dart';

// Lo que tiene puesto cada parte de la ficha de un servicio, en una línea: se lee con la
// parte cerrada, sin tener que abrirla para saber cómo está.

String variantsSummary(AppLocalizations l10n, ServiceSheet sheet) =>
    sheet.variants.isEmpty
    ? l10n.catalogSumNoVariants
    : sheet.variantNames.join(' · ');

String pricesSummary(AppLocalizations l10n, ServiceSheet sheet) {
  final own = sheet.levelPrices.length + sheet.professionalPrices.length;
  return own == 0 ? l10n.catalogSumSamePrice : l10n.catalogSumOwnPrices(own);
}

String timingSummary(AppLocalizations l10n, ServiceSheet sheet) {
  final timing = sheet.timing;
  final cleanup = timing.cleanupMinutes ?? 0;
  final days = timing.minDaysBetween;
  return [
    if (timing.phased)
      l10n.catalogSumPhased(timing.phasedMinutes)
    else
      l10n.catalogTimingStraight,
    if (cleanup > 0) l10n.catalogSumCleanup(cleanup),
    if (days != null) l10n.catalogSumMinDays(days),
  ].join(' · ');
}

String depositSummary(
  AppLocalizations l10n,
  ServiceSheet sheet,
  String currency,
) {
  final deposit = sheet.deposit;
  final value = deposit.value;
  if (value == null) {
    return l10n.catalogDepositNone;
  }
  return switch (deposit.kind) {
    DepositKind.none => l10n.catalogDepositNone,
    DepositKind.fixed => moneyText(value, currency),
    DepositKind.percent => l10n.catalogSumDepositPercent(numberText(value)),
  };
}

/// Los espacios son alternativas («Cabina 1 o Cabina 2»); las máquinas hacen falta todas.
String resourcesSummary(
  AppLocalizations l10n,
  ServiceSheet sheet,
  Catalog catalog,
) {
  final rooms = [
    for (final room in catalog.resources.rooms)
      if (sheet.roomIds.contains(room.id)) room.name,
  ];
  final equipment = [
    for (final machine in catalog.resources.equipment)
      if (sheet.equipmentIds.contains(machine.id)) machine.name,
  ];
  if (rooms.isEmpty && equipment.isEmpty) {
    return l10n.catalogSumNoResources;
  }
  return [
    if (rooms.isNotEmpty) rooms.join(' ${l10n.catalogSumOr} '),
    ...equipment,
  ].join(' · ');
}

/// [clinicalRecord] y [clinicalPhotos]: lo que el centro lleva. Sin ello el servicio no
/// lo pide, aunque lo tuviera puesto de antes.
String requirementsSummary(
  AppLocalizations l10n,
  ServiceSheet sheet, {
  required bool clinicalRecord,
  required bool clinicalPhotos,
}) {
  final asked = sheet.requirements;
  final parts = [
    switch (asked.effectiveRegistration) {
      RegistrationLevel.walkIn => null,
      RegistrationLevel.basic => l10n.catalogRegistrationBasic,
      RegistrationLevel.full => l10n.catalogRegistrationFull,
    },
    if (asked.consentId != null) l10n.templateConsent,
    if (clinicalRecord && asked.asksHealth) l10n.templateHealthQuestionnaire,
    if (clinicalPhotos && asked.photos != PhotosPolicy.none)
      l10n.catalogRequiresPhotos,
  ].nonNulls;
  return parts.isEmpty ? l10n.catalogSumNothing : parts.join(' · ');
}
