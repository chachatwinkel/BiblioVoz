import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import 'sale.dart';
import 'sales_report.dart';
import 'sale_repository.dart';
import 'sales_summary.dart';

class PantallaVentas extends StatefulWidget {
  /// La pantalla recibe el repositorio: no sabe si los datos vienen
  /// de un archivo o de una API.
  final SalesRepository repositorio;
  const PantallaVentas({super.key, required this.repositorio});

  @override
  State<PantallaVentas> createState() => _PantallaVentasState();
}

class _PantallaVentasState extends State<PantallaVentas> {
  late final Future<List<Sale>> _ventas = widget.repositorio.getSales();
  DateTimeRange? periodo;

  Future<void> _elegirPeriodo() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: periodo,
      locale: const Locale('es'),
    );
    if (r != null) setState(() => periodo = r);
  }

  @override
  Widget build(BuildContext context) {
    final f = DateFormat('dd/MM/yyyy', 'es_ES');
    final texto = periodo == null
        ? 'Todas las fechas'
        : '${f.format(periodo!.start)} – ${f.format(periodo!.end)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Informe de ventas')),
      body: FutureBuilder<List<Sale>>(
        future: _ventas,
        builder: (context, snap) {
                   if (snap.hasError) {
            return Center(
              child: Semantics(
                liveRegion: true,
                child: const Text('No se pudieron cargar las ventas.'),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Cargando ventas',
              ),
            );
          }
          final resumen = SalesSummary.from(
            snap.data!,
            desde: periodo?.start,
            hasta: periodo?.end,
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _elegirPeriodo,
                      icon: const Icon(Icons.date_range),
                      label: const Text('Elegir periodo'),
                    ),
                    if (periodo != null)
                      TextButton.icon(
                        onPressed: () => setState(() => periodo = null),
                        icon: const Icon(Icons.close),
                        label: const Text('Quitar filtro'),
                      ),
                    Semantics(
                      liveRegion: true,
                      child: Text('Periodo: $texto'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PdfPreview(
                  key: ValueKey(texto), // se regenera al cambiar el periodo
                  build: (formato) => SalesReport(resumen, texto).build(formato),
                  pdfFileName: 'informe_ventas.pdf',
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  actions: [
                    PdfPreviewAction(
                      icon: const Icon(Icons.save_alt,
                          semanticLabel: 'Guardar PDF'),
                      onPressed: (context, build, formato) async {
                        await Printing.sharePdf(
                            bytes: await build(formato),
                            filename: 'informe_ventas.pdf');
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}