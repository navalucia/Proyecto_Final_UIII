class Categoria {
  final String id;
  final String nombre;
  final String? urlIcono;
  final String? descripcion;

  Categoria({required this.id, required this.nombre, this.urlIcono, this.descripcion});

  factory Categoria.fromMap(String id, Map<String, dynamic> map) => Categoria(
    id: id,
    nombre: map['nombre'] ?? '',
    urlIcono: map['url_icono'],
    descripcion: map['descripcion'],
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'url_icono': urlIcono,
    'descripcion': descripcion,
  };
}