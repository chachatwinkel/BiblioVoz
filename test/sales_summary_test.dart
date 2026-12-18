import 'package:flutter_test/flutter_test.dart';

import 'package:biblio_voz/ventas/sale.dart';
import 'package:biblio_voz/ventas/sales_summary.dart';

Sale venta(int id, DateTime fecha, String categoria, int unidades,
        double precio) =>
    Sale(
      id: id,
      fecha: fecha,
      cliente: 'Cliente',
      producto: 'Producto $id',
      categoria: categoria,
      unidades: unidades,
      precio: precio,
    );

void main() {
  // A: 2 líneas, 5 unidades, 50 €  ·  B: 1 línea, 1 unidad, 80 €
  final tres = [
    venta(1, DateTime(2027, 1, 5, 10), 'A', 2, 10),
    venta(2, DateTime(2027, 1, 10, 9), 'B', 1, 80),
    venta(3, DateTime(2027, 1, 31, 18, 30), 'A', 3, 10),
  ];

  test('agrupa por categoría y ordena de mayor a menor importe', () {
    final r = SalesSummary.from(tres);

    expect(r.grupos.map((g) => g.categoria).toList(), ['B', 'A']);
    expect(r.grupos[0].importe, 80);
    expect(r.grupos[1].lineas, 2);
    expect(r.grupos[1].unidades, 5);
    expect(r.grupos[1].importe, 50);
  });

  test('calcula base, IVA (21 %) y total', () {
    final r = SalesSummary.from(tres);

    expect(r.categorias, 2);
    expect(r.lineas, 3);
    expect(r.unidades, 6);
    expect(r.base, 130);
    expect(r.iva, closeTo(27.3, 0.001));
    expect(r.total, closeTo(157.3, 0.001));
  });

  test('el filtro de fechas es inclusivo en el último día', () {
    final todas = [
      ...tres,
      venta(4, DateTime(2027, 2, 1, 0, 0), 'A', 1, 10), // día siguiente
      venta(5, DateTime(2026, 12, 31, 23, 59), 'B', 1, 80), // día anterior
    ];
    final r = SalesSummary.from(
      todas,
      desde: DateTime(2027, 1, 1),
      hasta: DateTime(2027, 1, 31),
    );

    // Entra la venta del 31 a las 18:30; quedan fuera las de 1/feb y 31/dic.
    expect(r.lineas, 3);
    expect(r.base, 130);
  });

  test('un periodo sin ventas devuelve un resumen vacío', () {
    final r = SalesSummary.from(
      tres,
      desde: DateTime(2030, 1, 1),
      hasta: DateTime(2030, 1, 31),
    );

    expect(r.vacio, isTrue);
    expect(r.total, 0);
  });
}