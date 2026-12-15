class Product {
  final String codigo, nombre, categoria;
  final int stock, stockMinimo;
  final double precio;

  const Product(this.codigo, this.nombre, this.categoria, this.stock,
      this.precio, this.stockMinimo);

  bool get stockBajo => stock < stockMinimo;
  double get valor => stock * precio;
}

const inventario = <Product>[
  Product('L001', 'Dune', 'Ciencia ficción', 8, 12.95, 3),
  Product('L002', 'Fundación', 'Ciencia ficción', 2, 10.95, 4),
  Product('L003', 'Neuromante', 'Ciencia ficción', 5, 11.50, 2),
  Product('L004', 'El problema de los tres cuerpos', 'Ciencia ficción', 1, 19.90, 3),
  Product('L005', 'El Hobbit', 'Fantasía', 12, 9.95, 5),
  Product('L006', 'El nombre del viento', 'Fantasía', 3, 14.95, 4),
  Product('L007', 'Harry Potter y la piedra filosofal', 'Fantasía', 15, 16.00, 6),
  Product('L008', 'Don Quijote de la Mancha', 'Clásico', 6, 13.90, 2),
  Product('L009', 'La Celestina', 'Clásico', 4, 8.50, 2),
  Product('L010', 'La sombra del viento', 'Misterio', 2, 12.50, 3),
  Product('L011', 'Estudio en escarlata', 'Misterio', 7, 7.95, 3),
  Product('L012', 'Sapiens', 'Divulgación', 9, 22.90, 4),
  Product('L013', 'Cosmos', 'Divulgación', 1, 24.00, 2),
];