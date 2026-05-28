class Pedido {
  final String id;
  final String idUsuario;
  final String idMetodoPago;
  final double total;
  final String estado;
  final String notasCliente;
  final String? direccionEntrega;
  final DateTime? fecha;

  Pedido({
    required this.id,
    required this.idUsuario,
    required this.idMetodoPago,
    required this.total,
    required this.estado,
    required this.notasCliente,
    this.direccionEntrega,
    this.fecha,
  });

  factory Pedido.fromMap(String id, Map<String, dynamic> map) => Pedido(
    id: id,
    idUsuario: map['id_usuario'] ?? '',
    idMetodoPago: map['id_metodo_pago'] ?? '',
    total: (map['total'] ?? 0.0).toDouble(),
    estado: map['estado'] ?? 'pendiente',
    notasCliente: map['notas_cliente'] ?? '',
    direccionEntrega: map['direccion_entrega'],
    fecha: map['fecha']?.toDate(),
  );

  Map<String, dynamic> toMap() => {
    'id_usuario': idUsuario,
    'id_metodo_pago': idMetodoPago,
    'total': total,
    'estado': estado,
    'notas_cliente': notasCliente,
    'direccion_entrega': direccionEntrega,
    'fecha': fecha,
  };

  Map<String, dynamic> toUpdateMap() => {
    'estado': estado,
    'notas_cliente': notasCliente,
    'direccion_entrega': direccionEntrega,
  };
}