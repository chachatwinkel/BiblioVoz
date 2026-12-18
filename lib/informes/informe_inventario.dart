import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'product.dart';
import 'report_template.dart';

class InventoryReport extends ReportTemplate {
  final List<Product> lista;
  final String filtro;
  InventoryReport(this.lista, this.filtro);

  @override
  String get title => 'Inventario de la biblioteca';

  @override
  String get subtitle => 'Filtro: $filtro';

  @override
  List<pw.Widget> buildContent() {
    final euros = NumberFormat.currency(locale: 'es_ES', symbol: '€');
    final unidades = lista.fold<int>(0, (suma, p) => suma + p.stock);
    final bajos = lista.where((p) => p.stockBajo).length;
    final total = lista.fold<double>(0, (suma, p) => suma + p.valor);

    return [
      if (lista.isEmpty)
        pw.Text('Ningún producto cumple el filtro.')
      else
        pw.TableHelper.fromTextArray(
          headers: [
            'Código', 'Nombre', 'Categoría', 'Stock', 'Mín.', 'Precio', 'Valor'
          ],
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
    ];
  }
}