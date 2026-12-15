import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'product.dart';

Future<Uint8List> generarInforme(
    PdfPageFormat formato, List<Product> lista, String filtro) async {
  final fecha = DateFormat('dd/MM/yyyy HH:mm', 'es_ES').format(DateTime.now());

  final euros = NumberFormat.currency(locale: 'es_ES', symbol: '€');
  final unidades = lista.fold<int>(0, (suma, p) => suma + p.stock);
  final bajos = lista.where((p) => p.stockBajo).length;
  final total = lista.fold<double>(0, (suma, p) => suma + p.valor);
  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    pageFormat: formato,
    theme: pw.ThemeData.withFont(
      base: await PdfGoogleFonts.robotoRegular(),
      bold: await PdfGoogleFonts.robotoBold(),
    ),
    header: (context) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Inventario de la biblioteca',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Text('Generado el $fecha'),
        pw.Divider(),
      ],
    ),
    footer: (context) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('Página ${context.pageNumber} de ${context.pagesCount}'),
    ),
    build: (context) => [
      pw.Text('Filtro: $filtro'),
      pw.SizedBox(height: 8),
      if (lista.isEmpty)
        pw.Text('Ningún producto cumple el filtro.')
      else
            pw.TableHelper.fromTextArray(
        headers: ['Código', 'Nombre', 'Categoría', 'Stock', 'Mín.', 'Precio', 'Valor'],
        data: lista
            .map((p) => [
                  p.codigo,
                  p.nombre,
                  p.categoria,
                  p.stock,
                  p.stockMinimo,
                  euros.format(p.precio),
                  euros.format(p.valor),
                ])
            .toList(),
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        cellStyle: const pw.TextStyle(fontSize: 9),
        cellAlignments: {
          for (var i = 3; i <= 6; i++) i: pw.Alignment.centerRight,
        },
        // La fila 0 es la cabecera; los datos empiezan en la 1.
        cellDecoration: (columna, dato, fila) =>
            fila > 0 && lista[fila - 1].stockBajo
                ? const pw.BoxDecoration(color: PdfColors.red100)
                : const pw.BoxDecoration(),
      ),
      pw.SizedBox(height: 16),
      pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(border: pw.Border.all()),
                child: pw.Text('Productos: ${lista.length}\n'
            'Unidades totales: $unidades\n'
            'Productos con stock bajo: $bajos\n'
            'Valor total del inventario: ${euros.format(total)}'),
      ),
    ],
  ));
  return doc.save();
}