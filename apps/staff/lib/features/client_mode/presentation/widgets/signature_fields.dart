import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import 'signature_pad.dart';

/// Dónde se firma un documento: el recuadro de la clienta y, si es menor de edad, debajo el
/// de quien la acompaña, cada uno con el nombre de quien firma.
class SignatureFields extends StatelessWidget {
  const SignatureFields({
    required this.client,
    required this.guardian,
    required this.clientName,
    required this.guardianName,
    required this.height,
    required this.enabled,
    super.key,
  });

  final SignatureController client;

  /// El recuadro de quien acompaña a una menor; `null` si la clienta es mayor de edad.
  final SignatureController? guardian;

  /// El nombre de pila de la clienta: con dos firmas hay que decir de quién es cada una.
  final String clientName;

  /// El nombre de quien la acompaña; `null` si la clienta es mayor de edad.
  final String? guardianName;

  /// El alto del recuadro cuando solo firma la clienta. Con dos firmas se reparten el sitio.
  final double height;

  /// `false` mientras se guardan las firmas.
  final bool enabled;

  // El alto de cada recuadro cuando firman dos.
  static const _sharedHeight = 132.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final guardian = this.guardian;
    final guardianName = this.guardianName;
    if (guardian == null || guardianName == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.clientSignatureLabel, style: text.labelSmall),
          const SizedBox(height: 12),
          SignaturePad(
            controller: client,
            label: l10n.clientSignatureLabel,
            hint: l10n.clientSignatureHint,
            height: height,
            enabled: enabled,
          ),
        ],
      );
    }
    final clientLabel = l10n.clientSignatureOf(clientName.toUpperCase());
    final guardianLabel = l10n.clientSignatureOf(guardianName.toUpperCase());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(clientLabel, style: text.labelSmall),
        const SizedBox(height: 8),
        SignaturePad(
          controller: client,
          label: clientLabel,
          hint: l10n.clientSignatureHint,
          height: _sharedHeight,
          enabled: enabled,
        ),
        const SizedBox(height: 14),
        Text(
          guardianLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.labelSmall,
        ),
        const SizedBox(height: 8),
        SignaturePad(
          controller: guardian,
          label: guardianLabel,
          hint: l10n.clientSignatureHint,
          height: _sharedHeight,
          enabled: enabled,
        ),
        const SizedBox(height: 6),
        Text(l10n.clientGuardianRole(clientName), style: text.bodySmall),
      ],
    );
  }
}
