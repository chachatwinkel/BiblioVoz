import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../informes/report_template.dart';
import 'sales_summary.dart';

class SalesReport extends ReportTemplate {
  final SalesSummary resumen;
  final String periodo;
  SalesReport(this.resumen, this.periodo);

  @override
  String get title => 'Informe de ventas por categoría';

  @override
  String get subtitle => 'Periodo: $periodo';

  @override
  List<pw.Widget> buildContent() {
    if (resumen.vacio) {
      return [pw.Text('No hay ventas en el periodo seleccionado.')];
    }

    final euros = NumberFormat.currency(locale: 'es_ES', symbol: '€');
    final fecha = DateFormat('dd/MM/yyyy HH:mm', 'es_ES');
    final negrita = pw.TextStyle(fontWeight: pw.FontWeight.bold);

    return [
      for (final g in resumen.grupos) ...[
        // Cabecera del grupo
        pw.Container(
          width: double.infinity,
          color: PdfColors.grey300,
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: pw.Text(g.categoria, style: negrita),
        ),
        // Detalle
        pw.TableHelper.fromTextArray(
          headers: [
            'Fecha', 'Cliente', 'Producto', 'Uds.', 'Precio', 'Importe'
          ],
          data: g.ventas
              .map((v) => [
                    fecha.format(v.fecha),
                    v.cliente,
                    v.producto,
                    v.unidades,
                    euros.format(v.precio),
                    euros.format(v.base),
                  ])
              .toList(),
          headerStyle: negrita,
          cellStyle: const pw.TextStyle(fontSize: 9),
          columnWidths: {
            0: const pw.FixedColumnWidth(78),
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(3),
            3: const pw.FixedColumnWidth(30),
            4: const pw.FixedColumnWidth(55),
            5: const pw.FixedColumnWidth(60),
          },
          cellAlignments: {
            for (var i = 3; i <= 5; i++) i: pw.Alignment.centerRight,
          },
        ),
        // Subtotal
        pw.Container(
          width: double.infinity,
          alignment: pw.Alignment.centerRight,
          padding: const pw.EdgeInsets.symmetric(vertical: 4),
          child: pw.Text(
            'Subtotal ${g.categoria}: ${g.lineas} líneas · '
            '${g.unidades} unidades · ${euros.format(g.importe)}',
            style: negrita,
          ),
        ),
        pw.SizedBox(height: 12),
      ],
      // Cuadro de totales
      pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(border: pw.Border.all()),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Categorías: ${resumen.categorias}'),
            pw.Text('Líneas: ${resumen.lineas}'),
            pw.Text('Unidades: ${resumen.unidades}'),
            pw.Text('Base imponible: ${euros.format(resumen.base)}'),
            pw.Text('IVA (${(tipoIva * 100).round()} %): '
                '${euros.format(resumen.iva)}'),
            pw.Text('Total: ${euros.format(resumen.total)}', style: negrita),
          ],
        ),
      ),
    ];
  }
}