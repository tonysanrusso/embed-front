/// El consentimiento de un servicio de la cita. Vale solo para ese servicio en esta cita.
class ConsentDocument {
  const ConsentDocument({
    required this.lineId,
    required this.serviceName,
    required this.title,
    required this.text,
  });

  final String lineId;
  final String serviceName;
  final String title;

  /// El documento, ya relleno con sus datos, el tratamiento, la fecha y la profesional.
  final String text;
}

/// Los consentimientos de un mismo documento del centro, como se le enseñan a la clienta
/// antes de firmar: dos zonas de láser comparten documento y salen en una sola línea.
class ConsentGroup {
  const ConsentGroup({required this.title, required this.documents});

  final String title;

  /// Uno por servicio: cada uno lleva el nombre de su tratamiento y de quien lo hace.
  final List<ConsentDocument> documents;

  /// Agrupa [consents] por documento, en el orden en que aparecen. Se reconocen por su
  /// título: el texto de cada uno ya está relleno con su servicio y no coincide.
  static List<ConsentGroup> of(List<ConsentDocument> consents) {
    final byTitle = <String, List<ConsentDocument>>{};
    for (final consent in consents) {
      byTitle.putIfAbsent(consent.title, () => []).add(consent);
    }
    return [
      for (final MapEntry(key: title, value: documents) in byTitle.entries)
        ConsentGroup(title: title, documents: documents),
    ];
  }
}
