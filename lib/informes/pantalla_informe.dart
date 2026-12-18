import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import 'informe_inventario.dart';
import 'product.dart';

class PantallaInforme extends StatefulWidget {
  const PantallaInforme({super.key});

  @override
  State<PantallaInforme> createState() => _PantallaInformeState();
}

class _PantallaInformeState extends State<PantallaInforme> {
  String categoria = 'Todas';
  bool soloBajo = false;

  @override
  Widget build(BuildContext context) {
    final categorias = ['Todas', ...inventario.map((p) => p.categoria).toSet()];
    final lista = inventario
        .where((p) => categoria == 'Todas' || p.categoria == categoria)
        .where((p) => !soloBajo || p.stockBajo)
        .toList();
    final filtro = 'Categoría: $categoria${soloBajo ? ' · Solo stock bajo' : ''}';

    return Scaffold(
      appBar: AppBar(title: const Text('Informe de inventario')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              initialValue: categoria,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: [
                for (final c in categorias)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => categoria = v!),
            ),
          ),
          SwitchListTile(
            title: const Text('Solo stock bajo'),
            value: soloBajo,
            onChanged: (v) => setState(() => soloBajo = v),
          ),
                    Semantics(
            liveRegion: true, // el lector de pantalla anuncia los cambios
            child: Text('Productos en el informe: ${lista.length}'),
          ),
          Expanded(
            child: PdfPreview(
              key: ValueKey(filtro), // se regenera al cambiar el filtro
             build: (formato) => InventoryReport(lista, filtro).build(formato),
              pdfFileName: 'informe_inventario.pdf',
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              actions: [
                PdfPreviewAction(
                  icon: const Icon(Icons.save_alt, semanticLabel: 'Guardar PDF'),
                  onPressed: (context, build, formato) async {
                    await Printing.sharePdf(
                        bytes: await build(formato),
                        filename: 'informe_inventario.pdf');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}