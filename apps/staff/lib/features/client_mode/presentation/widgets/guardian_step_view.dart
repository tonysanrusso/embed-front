import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/guardian.dart';
import 'client_buttons.dart';
import 'client_greeting.dart';

/// La clienta es menor de edad: su madre, su padre o su tutor dice quién es antes de nada,
/// porque firma con ella lo que venga después. Se le pide una sola vez.
class GuardianStepView extends StatefulWidget {
  const GuardianStepView({
    required this.clientName,
    required this.onContinue,
    super.key,
  });

  /// El nombre de pila de la clienta.
  final String clientName;

  /// Quien la acompaña ya ha dicho quién es.
  final ValueChanged<Guardian> onContinue;

  @override
  State<GuardianStepView> createState() => _GuardianStepViewState();
}

class _GuardianStepViewState extends State<GuardianStepView> {
  final _name = TextEditingController();
  final _document = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _document.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = _name.text.trim();
    final document = _document.text.trim();
    final ready = name.isNotEmpty && document.isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 460,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClientGreeting(
                greeting: l10n.clientGuardianTitle(widget.clientName),
                lead: l10n.clientGuardianLead,
              ),
              const Spacer(),
              FilledButton(
                onPressed: ready
                    ? () => widget.onContinue(
                        Guardian(name: name, document: document),
                      )
                    : null,
                style: ClientButtons.primary,
                child: Text(l10n.clientContinue, style: ClientButtons.label),
              ),
              const SizedBox(height: 12),
              Text(l10n.clientGuardianAlone, style: text.bodyMedium),
            ],
          ),
        ),
        const SizedBox(width: 48),
        Expanded(
          child: Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(36, 32, 36, 32),
              // Con el teclado en pantalla el alto se encoge: los campos se deslizan.
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.clientGuardianCard(widget.clientName),
                      style: text.headlineMedium?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _name,
                      maxLength: 200,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      // El botón se enciende en cuanto están los dos datos.
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.clientGuardianName,
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _document,
                      maxLength: 40,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.clientGuardianDocument,
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.clientGuardianNote(widget.clientName),
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
