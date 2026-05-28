class Producto {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final String categoriaId;
  final String urlImagen;
  final bool disponible;
  final bool destacado;
  final int stock;

  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.categoriaId,
    required this.urlImagen,
    required this.disponible,
    this.destacado = false,
    this.stock = 999,
  });

  factory Producto.fromMap(String id, Map<String, dynamic> map) => Producto(
    id: id,
    nombre: map['nombre'] ?? '',
    descripcion: map['descripcion'] ?? '',
    precio: (map['precio'] ?? 0.0).toDouble(),
    categoriaId: map['categoria_id'] ?? '',
    urlImagen: map['url_imagen'] ?? '',
    disponible: map['disponible'] ?? true,
    destacado: map['destacado'] ?? false,
    stock: map['stock'] ?? 999,
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'precio': precio,
    'categoria_id': categoriaId,
    'url_imagen': urlImagen,
    'disponible': disponible,
    'destacado': destacado,
    'stock': stock,
  };
} 