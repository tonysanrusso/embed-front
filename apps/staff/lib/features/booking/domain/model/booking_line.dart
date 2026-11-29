import 'booking_professional.dart';
import 'service_option.dart';
import 'variant_option.dart';

/// Un servicio de la cita que se está preparando, con quién lo hará.
class BookingLine {
  const BookingLine({
    required this.service,
    required this.professional,
    this.variant,
  });

  final ServiceOption service;
  final VariantOption? variant;
  final BookingProfessional professional;
}
