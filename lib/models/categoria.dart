class Categoria {
  final String id;
  final String nombre;
  final bool? activo;  // ✅ Nuevo campo: nullable para compatibilidad

  Categoria({required this.id, required this.nombre, this.activo = true});

  factory Categoria.fromMap(String id, Map<String, dynamic> map) => Categoria(
    id: id,
    nombre: map['nombre'] ?? '',
    activo: map['activo'] ?? true,  // ✅ Por defecto: activo
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'activo': activo,  // ✅ Incluir en Firestore
  };
}