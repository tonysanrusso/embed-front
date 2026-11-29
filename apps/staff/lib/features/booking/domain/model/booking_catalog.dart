import 'booking_professional.dart';
import 'service_option.dart';

/// Con qué se compone una cita: los servicios que el centro ofrece y sus profesionales.
class BookingCatalog {
  const BookingCatalog({required this.services, required this.professionals});

  final List<ServiceOption> services;
  final List<BookingProfessional> professionals;
}
