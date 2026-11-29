import 'variant_option.dart';

/// Lo que hay que elegir para reservar un servicio: quién puede hacerlo y, si las tiene,
/// en qué variante.
class ServiceChoices {
  const ServiceChoices({required this.professionalIds, required this.variants});

  /// Profesionales habilitadas para el servicio.
  final Set<String> professionalIds;

  /// Variantes que se ofrecen; vacía si el servicio no tiene.
  final List<VariantOption> variants;
}
