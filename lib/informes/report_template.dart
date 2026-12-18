import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Plantilla común: fija fuentes, márgenes, cabecera y pie.
/// Cada informe concreto solo aporta [title], [subtitle] y [buildContent].
abstract class ReportTemplate {
  String get title;
  String get subtitle;
  List<pw.Widget> buildContent();

  Future<Uint8List> build(PdfPageFormat formato) async {
    final fecha =
        DateFormat('dd/MM/yyyy HH:mm', 'es_ES').format(DateTime.now());

    final doc = pw.Document(title: title);
    doc.addPage(pw.MultiPage(
      pageFormat: formato,
      margin: const pw.EdgeInsets.all(40),
      theme: pw.ThemeData.withFont(
        base: await PdfGoogleFonts.robotoRegular(),
        bold: await PdfGoogleFonts.robotoBold(),
      ),
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title,
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Text(subtitle),
          pw.Text('Generado el $fecha',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          pw.Divider(),
        ],
      ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child:
            pw.Text('Página ${context.pageNumber} de ${context.pagesCount}'),
      ),
      build: (context) => buildContent(),
    ));
    return doc.save();
  }
}