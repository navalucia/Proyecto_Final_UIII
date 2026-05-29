class MetodoPago {
  final String id;
  final String nombre;
  final String estado; // ✅ String, NO bool

  MetodoPago({required this.id, required this.nombre, required this.estado});

  factory MetodoPago.fromMap(String id, Map<String, dynamic> map) => MetodoPago(
    id: id,
    nombre: map['nombre'] ?? '',
    estado: map['estado'] ?? 'activo', // ✅ String por defecto
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'estado': estado, // ✅ Guarda String en Firestore
  };
}