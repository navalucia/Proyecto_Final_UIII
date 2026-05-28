class CarritoItem {
  final String idProducto;
  final String nombre;
  final double precio;
  final String urlImagen;
  int cantidad;

  CarritoItem({
    required this.idProducto,
    required this.nombre,
    required this.precio,
    required this.urlImagen,
    this.cantidad = 1,
  });

  double get subtotal => precio * cantidad;

  Map<String, dynamic> toMap() => {
    'id_producto': idProducto,
    'nombre': nombre,
    'precio': precio,
    'url_imagen': urlImagen,
    'cantidad': cantidad,
    'subtotal': subtotal,
  };
}