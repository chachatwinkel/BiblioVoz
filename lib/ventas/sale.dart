class Sale {
  final int id;
  final DateTime fecha;
  final String cliente, producto, categoria;
  final int unidades;
  final double precio;

  const Sale({
    required this.id,
    required this.fecha,
    required this.cliente,
    required this.producto,
    required this.categoria,
    required this.unidades,
    required this.precio,
  });

  /// Importe sin IVA de la venta.
  double get base => unidades * precio;

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
        id: json['id'] as int,
        fecha: DateTime.parse(json['fecha'] as String),
        cliente: json['cliente'] as String,
        producto: json['producto'] as String,
        categoria: json['categoria'] as String,
        unidades: json['unidades'] as int,
        precio: (json['precio'] as num).toDouble(),
      );
}