import 'sale.dart';

/// Tipo de IVA aplicado a las ventas.
const double tipoIva = 0.21;

/// Ventas de una misma categoría, con sus subtotales.
class SalesGroup {
  final String categoria;
  final List<Sale> ventas;
  const SalesGroup(this.categoria, this.ventas);

  int get lineas => ventas.length;
  int get unidades => ventas.fold<int>(0, (s, v) => s + v.unidades);
  double get importe => ventas.fold<double>(0, (s, v) => s + v.base);
}

/// Resultado del cálculo: grupos por categoría y totales.
class SalesSummary {
  final List<SalesGroup> grupos;
  const SalesSummary._(this.grupos);

  /// Filtra por periodo (inclusivo en ambos días) y agrupa por categoría,
  /// de mayor a menor importe.
  factory SalesSummary.from(
    List<Sale> ventas, {
    DateTime? desde,
    DateTime? hasta,
  }) {
    final inicio =
        desde == null ? null : DateTime(desde.year, desde.month, desde.day);
    // El límite superior es el inicio del día siguiente, sin incluirlo:
    // así entra cualquier hora del último día (23:59 incluida).
    final fin =
        hasta == null ? null : DateTime(hasta.year, hasta.month, hasta.day + 1);

    final filtradas = ventas
        .where((v) =>
            (inicio == null || !v.fecha.isBefore(inicio)) &&
            (fin == null || v.fecha.isBefore(fin)))
        .toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));

    final porCategoria = <String, List<Sale>>{};
    for (final v in filtradas) {
      porCategoria.putIfAbsent(v.categoria, () => []).add(v);
    }
    final grupos = [
      for (final e in porCategoria.entries) SalesGroup(e.key, e.value),
    ]..sort((a, b) => b.importe.compareTo(a.importe));

    return SalesSummary._(grupos);
  }

  bool get vacio => grupos.isEmpty;
  int get categorias => grupos.length;
  int get lineas => grupos.fold<int>(0, (s, g) => s + g.lineas);
  int get unidades => grupos.fold<int>(0, (s, g) => s + g.unidades);
  double get base => grupos.fold<double>(0, (s, g) => s + g.importe);
  double get iva => base * tipoIva;
  double get total => base + iva;
}