import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'product.dart';

Future<Uint8List> generarInforme(
    PdfPageFormat formato, List<Product> lista, String filtro) async {
  final fecha = DateFormat('dd/MM/yyyy HH:mm', 'es_ES').format(DateTime.now());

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
        headers: ['Código', 'Nombre', 'Categoría', 'Stock', 'Mín.', 'Precio'],
        data: lista
            .map((p) => [p.codigo, p.nombre, p.categoria, p.stock, p.stockMinimo, p.precio])
            .toList(),
      ),
      pw.SizedBox(height: 16),
      pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(border: pw.Border.all()),
        child: pw.Text('Productos: ${lista.length}'),
      ),
    ],
  ));
  return doc.save();
}