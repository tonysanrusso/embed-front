/// Un motivo de la lista del centro para omitir un paso (por ejemplo, «la clienta no quiso
/// fotos»).
class SkipReason {
  const SkipReason({required this.id, required this.description});

  final String id;
  final String description;
}
