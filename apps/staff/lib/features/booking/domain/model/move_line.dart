/// Un servicio de una cita ya reservada que se va a cambiar: el que tenía, quizá con otra
/// profesional u otro servicio en su sitio, o uno que se le añade.
///
/// Si sigue con el mismo servicio y la misma profesional conserva el precio que se fijó al
/// reservar; si no, toma el de hoy. Lo decide el servidor.
class MoveLine {
  const MoveLine({
    required this.serviceId,
    required this.serviceName,
    required this.professionalId,
    required this.professionalName,
    this.lineId,
    this.variantId,
  });

  /// Con él el servidor sabe qué servicio de la cita es; `null` si se añade ahora.
  final String? lineId;
  final String serviceId;
  final String? variantId;
  final String serviceName;
  final String professionalId;
  final String professionalName;

  /// El mismo servicio de la cita, con lo mismo: no ha cambiado.
  bool sameAs(MoveLine other) =>
      lineId == other.lineId &&
      serviceId == other.serviceId &&
      variantId == other.variantId &&
      professionalId == other.professionalId;

  /// Este servicio, en el sitio de [previous]: es el mismo de la cita, con otra cosa.
  MoveLine inPlaceOf(MoveLine previous) => MoveLine(
    lineId: previous.lineId,
    serviceId: serviceId,
    variantId: variantId,
    serviceName: serviceName,
    professionalId: professionalId,
    professionalName: professionalName,
  );
}
