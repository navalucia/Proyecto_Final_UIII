class DetallePedido {
  final String id;
  final String idPedido;
  final String idProducto;
  final int cantidad;
  final double subtotal;

  DetallePedido({
    required this.id,
    required this.idPedido,
    required this.idProducto,
    required this.cantidad,
    required this.subtotal,
  });

  double get precioTotal => subtotal;

  factory DetallePedido.fromMap(String id, Map<String, dynamic> map) => DetallePedido(
    id: id,
    idPedido: map['id_pedido'] ?? '',
    idProducto: map['id_producto'] ?? '',
    cantidad: map['cantidad'] ?? 0,
    subtotal: (map['subtotal'] ?? map['precio_total'] ?? 0.0).toDouble(),
  );

  Map<String, dynamic> toMap() => {
    'id_pedido': idPedido,
    'id_producto': idProducto,
    'cantidad': cantidad,
    'subtotal': subtotal,
    'precio_total': precioTotal,
  };
}