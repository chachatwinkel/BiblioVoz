import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import 'informe_inventario.dart';
import 'product.dart';

class PantallaInforme extends StatelessWidget {
  const PantallaInforme({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informe de inventario')),
      body: PdfPreview(
        build: (formato) => generarInforme(formato, inventario, 'Todas'),
        pdfFileName: 'informe_inventario.pdf',
      ),
    );
  }
}