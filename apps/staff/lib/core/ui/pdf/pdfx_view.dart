import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../files/viewed_pdfs.dart';

/// Un PDF pintado con el motor del dispositivo, para leerlo: sus páginas una debajo de
/// otra. El motor lo guarda en un fichero temporal mientras lo pinta; al cerrarlo se borra.
class PdfxView extends StatefulWidget {
  const PdfxView({required this.bytes, super.key});

  final Uint8List bytes;

  @override
  State<PdfxView> createState() => _PdfxViewState();
}

class _PdfxViewState extends State<PdfxView> {
  late final _controller = PdfController(
    document: PdfDocument.openData(widget.bytes),
  );

  @override
  void dispose() {
    _controller.dispose();
    unawaited(clearViewedPdfs());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PdfView(
      controller: _controller,
      scrollDirection: Axis.vertical,
      pageSnapping: false,
      backgroundDecoration: const BoxDecoration(color: AppColors.graphite),
    );
  }
}
