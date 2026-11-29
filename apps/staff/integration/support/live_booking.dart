import 'package:embed_staff/features/agenda/data/agenda_api_gateway.dart';
import 'package:embed_staff/features/booking/data/booking_api_gateway.dart';
import 'package:embed_staff/features/booking/domain/model/booking_line.dart';
import 'package:embed_staff/features/booking/domain/model/booking_offer.dart';
import 'package:embed_staff/features/booking/domain/model/booking_professional.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reserva [serviceName] para esa clienta a tres días vista o más, en el último hueco del
/// primer día que tenga alguno, con [note] para reconocer la cita. Devuelve el día y quién
/// lo hace. Lo comparten las pruebas contra el back real.
///
/// Las citas que estas pruebas cobran se quedan en la agenda del centro local, y pasada
/// tras pasada llenan los días siguientes: por eso se mira hasta dos meses vista y con
/// cualquiera de quienes hacen el servicio.
Future<({DateTime day, BookingProfessional professional})> bookService(
  BookingApiGateway booking,
  AgendaApiGateway agenda, {
  required String serviceName,
  required String clientId,
  required String note,
}) async {
  final today = (await agenda.now()).day;
  final catalog = await booking.loadCatalog();
  final service = catalog.services.firstWhere((s) => s.name == serviceName);
  final choices = await booking.serviceChoices(service.id);
  final able = [
    for (final professional in catalog.professionals)
      if (choices.professionalIds.contains(professional.id)) professional,
  ];

  BookingOffer? offer;
  late DateTime day;
  late BookingProfessional professional;
  late List<BookingLine> lines;
  for (var ahead = 3; ahead < 60 && offer == null; ahead++) {
    day = DateTime.utc(today.year, today.month, today.day + ahead);
    for (final candidate in able) {
      final wanted = [BookingLine(service: service, professional: candidate)];
      final found = await booking.findSlots(
        day: day,
        clientId: clientId,
        lines: wanted,
        fromNow: false,
      );
      if (found.slots.isNotEmpty) {
        offer = found;
        professional = candidate;
        lines = wanted;
        break;
      }
    }
  }
  expect(offer, isNotNull, reason: 'no hay huecos en los próximos días');
  await booking.book(
    clientId: clientId,
    lines: lines,
    slot: offer!.slots.last,
    notes: note,
  );
  return (day: day, professional: professional);
}
