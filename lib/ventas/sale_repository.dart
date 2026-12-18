import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'sale.dart';

/// Contrato: quien use las ventas solo conoce esto, no de dónde vienen.
abstract class SalesRepository {
  Future<List<Sale>> getSales();
}

/// Lee las ventas del archivo JSON incluido en los assets.
class AssetSalesRepository implements SalesRepository {
  final String ruta;
  const AssetSalesRepository([this.ruta = 'assets/data/ventas.json']);

  @override
  Future<List<Sale>> getSales() async {
    final texto = await rootBundle.loadString(ruta);
    final lista = jsonDecode(texto) as List<dynamic>;
    return lista
        .map((e) => Sale.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}