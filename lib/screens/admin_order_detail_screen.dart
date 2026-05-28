import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/pedido.dart' show Pedido;
import '../models/detallepedido.dart' show DetallePedido;
import '../models/producto.dart';
import '../services/pedido_service.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart'; // ← IMPORT NECESARIO

class AdminOrderDetailScreen extends StatelessWidget {
  final String idPedido;
  final Pedido pedido;
  const AdminOrderDetailScreen({super.key, required this.idPedido, required this.pedido});

  @override
  Widget build(BuildContext context) {
    final _service = PedidoService();
    final fecha = pedido.fecha != null ? DateFormat('dd/MM HH:mm').format(pedido.fecha!) : 'Sin fecha';
    final colorEstado = _getColorEstado(pedido.estado);

    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('🔍 Detalle')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(margin: const EdgeInsets.all(12), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Pedido #${idPedido.substring(0,8)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Fecha: $fecha'),
              Text('Usuario ID: ${pedido.idUsuario}'),
              Text('Pago ID: ${pedido.idMetodoPago}'),
              Text('Total: \$${pedido.total.toStringAsFixed(2)}', style: TextStyle(color: AppTheme.cafeMedio, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButton<String>(value: pedido.estado, items: ['pendiente','preparando','completado','cancelado'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(), onChanged:(v)=>_service.actualizarEstado(idPedido,v!)),
            ]))),
            const Padding(padding: EdgeInsets.symmetric(horizontal:12), child: Text('Productos', style: TextStyle(fontWeight:FontWeight.bold))),
            StreamBuilder<List<DetallePedido>>(stream: _service.streamDetalles(idPedido), builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              if (snapshot.data!.isEmpty) return const Padding(padding:EdgeInsets.all(20), child: Text('Sin productos'));
              return ListView.builder(shrinkWrap:true, physics:const NeverScrollableScrollPhysics(), itemCount: snapshot.data!.length, itemBuilder: (_,i) {
                final det = snapshot.data![i];
                return FutureBuilder<Producto?>(future: _getProducto(det.idProducto), builder: (context, s) {
                  final p = s.data;
                  return Card(margin: const EdgeInsets.symmetric(horizontal:12, vertical:4), child: ListTile(
                    leading: WebImage(url: p?.urlImagen, width:50, height:50, placeholderIcon: Icons.coffee),
                    title: Text(p?.nombre ?? 'Producto'),
                    trailing: Text('\$${det.subtotal.toStringAsFixed(2)} x${det.cantidad}'),
                  ));
                });
              });
            }),
          ],
        ),
      ),
    );
  }

  Future<Producto?> _getProducto(String id) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('productos').doc(id).get();
      return doc.exists ? Producto.fromMap(doc.id, doc.data()!) : null;
    } catch (_) {
      return null;
    }
  }

  Color _getColorEstado(String e) {
    if (e=='completado') return Colors.green;
    if (e=='cancelado') return Colors.red;
    return Colors.orange;
  }
}