import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Un documento abierto para que la clienta lo lea. Si no cabe entero, se desliza: la
/// barra de la derecha lo deja ver.
class DocumentCard extends StatefulWidget {
  const DocumentCard({required this.title, required this.child, super.key});

  final String title;

  /// Lo que se lee: un [DocumentText] o varios, o sus respuestas.
  final Widget child;

  @override
  State<DocumentCard> createState() => _DocumentCardState();
}

class _DocumentCardState extends State<DocumentCard> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(36, 32, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              widget.title,
              style: text.headlineMedium?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.only(right: 16),
                child: widget.child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El texto de un documento, con la letra y el aire con los que se lee entero.
class DocumentText extends StatelessWidget {
  const DocumentText(this.body, {super.key});

  final String body;

  @override
  Widget build(BuildContext context) => Text(
    body,
    style: Theme.of(context).textTheme.bodyLarge
        ?.copyWith(fontSize: 17, height: 1.6, color: AppColors.ink),
  );
}
