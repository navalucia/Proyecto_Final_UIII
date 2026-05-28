import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/pedido.dart';
import '../models/detallepedido.dart';
import '../models/producto.dart';
import '../services/pedido_service.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';

class OrderDetailScreen extends StatelessWidget {
  final String idPedido;
  final Pedido pedido;

  const OrderDetailScreen({super.key, required this.idPedido, required this.pedido});

  @override
  Widget build(BuildContext context) {
    final _service = PedidoService();
    final fecha = pedido.fecha != null ? DateFormat('dd/MM/yyyy HH:mm').format(pedido.fecha!) : 'Sin fecha';
    final colorEstado = _getColorEstado(pedido.estado);

    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('📦 Detalle del Pedido')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📋 Resumen del Pedido
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Pedido #${idPedido.substring(0, 8)}', 
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.cafeOscuro)),
                        Chip(
                          label: Text(pedido.estado.toUpperCase(), 
                              style: const TextStyle(color: Colors.white, fontSize: 12)),
                          backgroundColor: colorEstado,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _infoRow(Icons.calendar_today, 'Fecha: $fecha'),
                    _infoRow(Icons.payment, 'Método de Pago ID: ${pedido.idMetodoPago}'),
                    if (pedido.direccionEntrega != null) 
                      _infoRow(Icons.location_on, 'Entrega: ${pedido.direccionEntrega}'),
                    if (pedido.notasCliente.isNotEmpty) 
                      _infoRow(Icons.note, 'Notas: ${pedido.notasCliente}'),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('TOTAL:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('\$${pedido.total.toStringAsFixed(2)}', 
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 🛒 Lista de Productos
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Productos del Pedido', 
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.cafeOscuro)),
            ),
            const SizedBox(height: 8),
            
            StreamBuilder<List<DetallePedido>>(
              stream: _service.streamDetalles(idPedido),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio)));
                }
                final detalles = snapshot.data!;
                if (detalles.isEmpty) {
                  return const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('No hay productos en este pedido')));
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: detalles.length,
                  itemBuilder: (_, i) => _detalleItem(detalles[i]),
                );
              },
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [Icon(icon, size: 18, color: AppTheme.cafeMedio), const SizedBox(width: 8), Text(text, style: const TextStyle(fontSize: 14))]),
  );

  Widget _detalleItem(DetallePedido det) {
    return FutureBuilder<Producto?>(
      future: _getProducto(det.idProducto),
      builder: (context, snapshot) {
        final producto = snapshot.data;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: WebImage(url: producto?.urlImagen, width: 60, height: 60, placeholderIcon: Icons.coffee),
            title: Text(producto?.nombre ?? 'Producto no disponible', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: producto != null ? Text(producto.descripcion, maxLines: 2, overflow: TextOverflow.ellipsis) : null,
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('x${det.cantidad}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('\$${det.subtotal.toStringAsFixed(2)}', style: TextStyle(color: AppTheme.cafeMedio, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Producto?> _getProducto(String idProducto) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('productos').doc(idProducto).get();
      return doc.exists ? Producto.fromMap(doc.id, doc.data()!) : null;
    } catch (_) {
      return null;
    }
  }

  Color _getColorEstado(String estado) {
    switch (estado) {
      case 'completado': return Colors.green;
      case 'cancelado': return Colors.red;
      case 'enviado': return Colors.blue;
      case 'preparando': return Colors.orange;
      default: return Colors.grey;
    }
  }
}