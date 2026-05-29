class Producto {
  final String id;
  final String nombre;
  final String categoria;       // Nombre de la categoría (para mostrar)
  final String idCategorias;    // ID de referencia a la tabla categorias
  final int precio;             // int64 en Firestore
  final String urlImagen;
  final bool disponible;

  Producto({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.idCategorias,
    required this.precio,
    required this.urlImagen,
    required this.disponible,
  });

  factory Producto.fromMap(String id, Map<String, dynamic> map) => Producto(
    id: id,
    nombre: map['nombre'] ?? '',
    categoria: map['categoria'] ?? '',
    idCategorias: map['id_categorias'] ?? '',
    precio: (map['precio'] as num?)?.toInt() ?? 0,
    urlImagen: map['url_imagen'] ?? '',
    disponible: map['disponible'] ?? true,
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'categoria': categoria,
    'id_categorias': idCategorias,
    'precio': precio,
    'url_imagen': urlImagen,
    'disponible': disponible,
  };
}