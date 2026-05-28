class Usuario {
  final String id;
  final String nombre;
  final String email;
  final String telefono;
  final String? urlFoto;
  final String rol;
  final DateTime? fechaRegistro;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.telefono,
    this.urlFoto,
    this.rol = 'cliente',
    this.fechaRegistro,
  });

  factory Usuario.fromMap(String id, Map<String, dynamic> map) => Usuario(
    id: id,
    nombre: map['nombre'] ?? '',
    email: map['email'] ?? '',
    telefono: map['telefono'] ?? '',
    urlFoto: map['url_foto'],
    rol: map['rol'] ?? 'cliente',
    fechaRegistro: map['fecha_registro']?.toDate(),
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'email': email,
    'telefono': telefono,
    'url_foto': urlFoto,
    'rol': rol,
    'fecha_registro': fechaRegistro,
  };
}