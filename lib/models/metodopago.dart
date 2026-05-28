class MetodoPago {
  final String id;
  final String nombre;
  final String estado;

  MetodoPago({required this.id, required this.nombre, required this.estado});

  factory MetodoPago.fromMap(String id, Map<String, dynamic> map) => MetodoPago(
    id: id,
    nombre: map['nombre'] ?? '',
    estado: map['estado'] ?? 'activo',
  );

  Map<String, dynamic> toMap() => {'nombre': nombre, 'estado': estado};
}