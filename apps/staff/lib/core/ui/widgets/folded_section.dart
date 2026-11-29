import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Lo que se aparta del resto, plegado bajo su título: se despliega al tocarlo. Para lo que
/// conviene tener a mano sin que estorbe, como lo que ya no se usa o lo que ya pasó.
class FoldedSection extends StatefulWidget {
  const FoldedSection({required this.title, required this.children, super.key});

  /// Qué hay dentro y cuántos: «2 que ya no se usan».
  final String title;
  final List<Widget> children;

  @override
  State<FoldedSection> createState() => _FoldedSectionState();
}

class _FoldedSectionState extends State<FoldedSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: InkWell(
            onTap: () => setState(() => _open = !_open),
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.expand_more,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: _open
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: widget.children,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
