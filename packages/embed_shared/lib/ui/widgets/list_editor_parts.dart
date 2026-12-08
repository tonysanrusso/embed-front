import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';

/// Las piezas con las que se edita una lista ordenada de cosas que se abren para
/// cambiarlas: las preguntas de un cuestionario, los campos de una plantilla de notas.

/// Los textos de esas piezas, que pone cada app con los suyos.
class ListEditorWords {
  const ListEditorWords({
    required this.moveUp,
    required this.moveDown,
    required this.change,
    required this.remove,
    required this.done,
    required this.addOption,
    required this.option,
  });

  final String moveUp;
  final String moveDown;
  final String change;
  final String remove;
  final String done;
  final String addOption;

  /// El rótulo de la opción que hace ese número.
  final String Function(int number) option;
}

/// Una casilla que lleva lo suyo escrito desde que aparece y avisa de cada cambio.
class InlineField extends StatefulWidget {
  const InlineField({
    required this.initial,
    required this.label,
    required this.maxLength,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final String initial;
  final String label;
  final int maxLength;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  State<InlineField> createState() => _InlineFieldState();
}

class _InlineFieldState extends State<InlineField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    enabled: widget.enabled,
    maxLength: widget.maxLength,
    textCapitalization: TextCapitalization.sentences,
    onChanged: widget.onChanged,
    decoration: InputDecoration(
      labelText: widget.label,
      counterText: '',
      filled: true,
      fillColor: AppColors.white,
    ),
  );
}

/// Una de la lista en dos líneas: qué es y cómo se responde o se rellena, o lo que le
/// falta para poder guardarse.
class EntryLine extends StatelessWidget {
  const EntryLine({
    required this.title,
    required this.summary,
    required this.flawed,
    super.key,
  });

  final String title;
  final String summary;
  final bool flawed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleMedium),
        Text(
          summary,
          style: text.bodyMedium?.copyWith(
            color: flawed ? AppColors.danger : AppColors.inkMuted,
          ),
        ),
      ],
    );
  }
}

/// Una de la lista, cerrada: lo suyo, las flechas para ordenarla, y abrirla o quitarla.
/// Lo que no se puede hacer llega como `null`.
class OrderedRow extends StatelessWidget {
  const OrderedRow({
    required this.words,
    required this.child,
    required this.onUp,
    required this.onDown,
    required this.onOpen,
    required this.onRemove,
    super.key,
  });

  final ListEditorWords words;
  final Widget child;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback? onOpen;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: child),
          IconButton(
            tooltip: words.moveUp,
            onPressed: onUp,
            icon: const Icon(Icons.arrow_upward),
          ),
          IconButton(
            tooltip: words.moveDown,
            onPressed: onDown,
            icon: const Icon(Icons.arrow_downward),
          ),
          TextButton(onPressed: onOpen, child: Text(words.change)),
          const SizedBox(width: 8),
          TextButton(onPressed: onRemove, child: Text(words.remove)),
        ],
      ),
    );
  }
}

/// Una de la lista, abierta: su formulario sobre un fondo que la separa de las demás, con
/// «Listo» para cerrarla.
class OpenEntry extends StatelessWidget {
  const OpenEntry({
    required this.words,
    required this.children,
    required this.onDone,
    super.key,
  });

  final ListEditorWords words;
  final List<Widget> children;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    // Con su propio material: las casillas de marcar pintan su tinta sobre él.
    child: Material(
      color: AppColors.stone,
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...children,
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton(onPressed: onDone, child: Text(words.done)),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Las opciones entre las que se elige: una casilla por cada una, quitarlas y añadir más.
class OptionsEditor extends StatelessWidget {
  const OptionsEditor({
    required this.words,
    required this.keyPrefix,
    required this.options,
    required this.min,
    required this.max,
    required this.enabled,
    required this.onChanged,
    required this.onRemoved,
    required this.onAdded,
    super.key,
  });

  final ListEditorWords words;

  /// Distingue estas casillas de las de otra, y cambia cuando dejan de ser las mismas,
  /// para que ninguna herede lo escrito en otra.
  final String keyPrefix;
  final List<String> options;

  /// Con menos no se deja quitar; con [max] no se deja añadir.
  final int min;
  final int max;
  final bool enabled;
  final void Function(int index, String value) onChanged;
  final ValueChanged<int> onRemoved;
  final VoidCallback onAdded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InlineField(
                  key: ValueKey('$keyPrefix-$i'),
                  initial: options[i],
                  label: words.option(i + 1),
                  maxLength: 200,
                  enabled: enabled,
                  onChanged: (value) => onChanged(i, value),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: enabled && options.length > min
                    ? () => onRemoved(i)
                    : null,
                child: Text(words.remove),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            onPressed: enabled && options.length < max ? onAdded : null,
            child: Text(words.addOption),
          ),
        ),
      ],
    );
  }
}
