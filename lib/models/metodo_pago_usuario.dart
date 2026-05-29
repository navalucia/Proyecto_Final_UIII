class MetodoPagoUsuario {
  final String id;
  final String idUsuario;
  final String tipo; // 'tarjeta' | 'efectivo' | 'nativo'
  final String? nombreTarjeta; // Visa, MasterCard, etc.
  final String? ultimos4Digitos; // "1234"
  final String? tokenPago; // Para pagos nativos
  final bool esPredeterminado;
  final DateTime? fechaRegistro;

  MetodoPagoUsuario({
    required this.id,
    required this.idUsuario,
    required this.tipo,
    this.nombreTarjeta,
    this.ultimos4Digitos,
    this.tokenPago,
    this.esPredeterminado = false,
    this.fechaRegistro,
  });

  factory MetodoPagoUsuario.fromMap(String id, Map<String, dynamic> map) => MetodoPagoUsuario(
    id: id,
    idUsuario: map['id_usuario'] ?? '',
    tipo: map['tipo'] ?? 'efectivo',
    nombreTarjeta: map['nombre_tarjeta'],
    ultimos4Digitos: map['ultimos_4_digitos'],
    tokenPago: map['token_pago'],
    esPredeterminado: map['es_predeterminado'] ?? false,
    fechaRegistro: map['fecha_registro']?.toDate(),
  );

  Map<String, dynamic> toMap() => {
    'id_usuario': idUsuario,
    'tipo': tipo,
    'nombre_tarjeta': nombreTarjeta,
    'ultimos_4_digitos': ultimos4Digitos,
    'token_pago': tokenPago,
    'es_predeterminado': esPredeterminado,
    'fecha_registro': fechaRegistro,
  };

  String get descripcion {
    if (tipo == 'efectivo') return '💵 Efectivo en ventanilla';
    if (tipo == 'nativo') return '📱 Pago con el celular';
    return '💳 $nombreTarjeta •••• $ultimos4Digitos';
  }
}