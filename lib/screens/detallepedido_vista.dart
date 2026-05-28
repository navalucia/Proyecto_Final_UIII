import 'package:flutter/material.dart';
import '../models/detallepedido.dart';
import '../theme/app_theme.dart';

class DetallePedidoVista extends StatelessWidget {
  final List<DetallePedido> detalles;

  const DetallePedidoVista({super.key, required this.detalles});

  @override
  Widget build(BuildContext context) {
    // Lista agrupada, sin botones de editar/eliminar
    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: detalles.length,
      itemBuilder: (context, i) {
        final d = detalles[i];
        return ListTile(
          leading: const Icon(Icons.receipt, color: AppTheme.cafeMedio),
          title: Text('Pedido: ${d.idPedido}'),
          subtitle: Text('${d.cantidad}x Producto ${d.idProducto} → \$${d.precioTotal}'),
          // ❌ Sin trailing con edit/delete
        );
      },
    );
  }
}