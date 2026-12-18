import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../informes/report_template.dart';
import 'sales_summary.dart';
import 'dart:math';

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
      pw.Text('Importe por categoría (sin IVA)', style: negrita),
      pw.SizedBox(height: 6),
      _grafico(resumen),
      pw.SizedBox(height: 16),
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

/// Marcas "redondas" para el eje Y: 0, 500, 1000... (unas 5 como máximo).
List<double> _marcasEje(double maximo) {
  if (maximo <= 0) return [0, 1];
  final bruto = maximo / 5;
  final potencia = pow(10, (log(bruto) / ln10).floor()).toDouble();
  final f = bruto / potencia;
  final paso = (f <= 1 ? 1 : f <= 2 ? 2 : f <= 5 ? 5 : 10) * potencia;
  final n = (maximo / paso).ceil();
  return [for (var i = 0; i <= n; i++) i * paso];
}

pw.Widget _grafico(SalesSummary resumen) {
  final euros =
      NumberFormat.currency(locale: 'es_ES', symbol: '€', decimalDigits: 0);
  final etiquetas = resumen.grupos.map((g) => g.categoria).toList();
  final marcas = _marcasEje(resumen.grupos.first.importe);

  return pw.SizedBox(
    height: 200,
    child: pw.Chart(
      grid: pw.CartesianGrid(
        xAxis: pw.FixedAxis.fromStrings(
          etiquetas,
          marginStart: 30,
          marginEnd: 30,
          ticks: true,
        ),
        yAxis: pw.FixedAxis(
          marcas,
          format: (v) => euros.format(v),
          divisions: true,
        ),
      ),
      datasets: [
        pw.BarDataSet(
          color: PdfColors.blueGrey600,
          width: 28,
          data: [
            for (var i = 0; i < resumen.grupos.length; i++)
              pw.PointChartValue(i.toDouble(), resumen.grupos[i].importe),
          ],
        ),
      ],
    ),
  );
}