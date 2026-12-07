/// De qué va un mensaje a la clienta.
enum MessageKind {
  /// El recordatorio de la cita, la víspera.
  appointmentReminder,

  /// El aviso de que la cita ha pasado a otro día.
  rescheduleNotice,

  /// Lo que acompaña al comprobante de una compra: el correo que lo lleva adjunto y el
  /// WhatsApp que lleva su enlace.
  receiptDelivery,

  /// El correo que acompaña a la copia de lo que la clienta firma.
  signedDocument;

  /// Habla de una cita: es el que sabe qué servicios lleva.
  bool get aboutAppointment =>
      this == appointmentReminder || this == rescheduleNotice;

  /// Los datos que ese mensaje sabe rellenar por ese canal, en el orden en que se ofrecen.
  /// En un comprobante o en la copia de un documento no hay servicios que decir; y el
  /// enlace al comprobante solo va en su WhatsApp: en el correo va adjunto.
  List<MessageField> fieldsFor(MessageChannel channel) => [
    for (final field in MessageField.values)
      if ((field != MessageField.services || aboutAppointment) &&
          (field != MessageField.link ||
              (this == receiptDelivery && channel == MessageChannel.whatsapp)))
        field,
  ];
}

/// Por dónde sale: el correo sale solo; el WhatsApp lo envía recepción.
enum MessageChannel { email, whatsapp }

/// Un dato que se rellena solo en cada mensaje.
enum MessageField {
  clientFirstName('client.firstName'),
  clientFullName('client.fullName'),
  date('date'),
  time('time'),
  services('services'),
  centerName('center.name'),
  centerAddress('center.address'),
  centerPhone('center.phone'),
  centerWhatsapp('center.whatsapp'),

  /// El enlace que abre el comprobante.
  link('link');

  const MessageField(this.key);

  /// Cómo lo llama el servidor.
  final String key;

  /// Como va escrito dentro del texto.
  String get token => '{{$key}}';
}

/// Lo que le falta a un texto para poder guardarse.
enum MessageFlaw {
  noBody,

  /// Un correo lleva asunto.
  noSubject,

  /// Lleva entre llaves algo que ese mensaje no sabe rellenar.
  strangeField,

  /// Quedan llaves dobles sueltas: un dato a medio escribir.
  looseBraces,
}

/// El texto de un mensaje, con sus datos sin rellenar. Un WhatsApp no lleva asunto.
class MessageText {
  const MessageText({required this.body, this.subject = ''});

  static const maxSubject = 200;
  static const maxBody = 2000;

  // La misma forma que reconoce el servidor: admite espacios dentro de las llaves.
  static final _field = RegExp(r'\{\{\s*([A-Za-z][A-Za-z0-9.]*)\s*\}\}');

  static final _byKey = {
    for (final field in MessageField.values) field.key: field,
  };

  final String subject;
  final String body;

  /// Como se guardaría: sin espacios de más alrededor.
  MessageText get clean =>
      MessageText(subject: subject.trim(), body: body.trim());

  Iterable<String> get _parts => [subject, body];

  /// Los datos que lleva, estén en el asunto o en el texto.
  Set<MessageField> get used => {
    for (final part in _parts)
      for (final match in _field.allMatches(part)) ?_byKey[match.group(1)],
  };

  /// Lo primero que lleva entre llaves y que ese mensaje no sabe rellenar, tal como está
  /// escrito; `null` si no hay nada así.
  String? strangerIn(MessageKind kind, MessageChannel channel) {
    final known = {for (final field in kind.fieldsFor(channel)) field.key};
    for (final part in _parts) {
      for (final match in _field.allMatches(part)) {
        if (!known.contains(match.group(1))) {
          return match.group(0);
        }
      }
    }
    return null;
  }

  bool get _looseBraces => _parts.any((part) {
    final rest = part.replaceAll(_field, '');
    return rest.contains('{{') || rest.contains('}}');
  });

  /// Por qué no se puede guardar así, o `null` si se puede.
  MessageFlaw? flawFor(MessageKind kind, MessageChannel channel) {
    if (body.trim().isEmpty) {
      return MessageFlaw.noBody;
    }
    if (channel == MessageChannel.email && subject.trim().isEmpty) {
      return MessageFlaw.noSubject;
    }
    if (strangerIn(kind, channel) != null) {
      return MessageFlaw.strangeField;
    }
    return _looseBraces ? MessageFlaw.looseBraces : null;
  }

  /// El mensaje como le llega a la clienta, con cada dato en su sitio, igual que al
  /// enviarlo: uno sin valor se queda vacío, y una línea del texto cuyos datos están todos
  /// vacíos no sale (un centro sin dirección no envía «Dirección: .»), sin dejar dos
  /// líneas en blanco seguidas donde había una a cada lado.
  MessageText filled(Map<MessageField, String> values) {
    String value(Match match) => values[_byKey[match.group(1)]] ?? '';
    String fill(String part) => part.replaceAllMapped(_field, value);
    final kept = <String>[];
    var afterDropped = false;
    for (final line in body.split('\n')) {
      final fields = _field.allMatches(line);
      if (fields.isNotEmpty &&
          fields.every((field) => value(field).trim().isEmpty)) {
        afterDropped = true;
        continue;
      }
      final repeatedGap =
          line.trim().isEmpty &&
          afterDropped &&
          (kept.isEmpty || kept.last.trim().isEmpty);
      afterDropped = false;
      if (!repeatedGap) {
        kept.add(fill(line));
      }
    }
    return MessageText(subject: fill(subject), body: kept.join('\n').trim());
  }

  @override
  bool operator ==(Object other) =>
      other is MessageText && other.subject == subject && other.body == body;

  @override
  int get hashCode => Object.hash(subject, body);
}

/// El texto que el centro usa para un mensaje por un canal.
class CenterMessage {
  const CenterMessage({
    required this.kind,
    required this.channel,
    required this.text,
    required this.custom,
  });

  final MessageKind kind;
  final MessageChannel channel;
  final MessageText text;

  /// Lo ha escrito el centro. Si no, es el que la plataforma propone.
  final bool custom;
}
