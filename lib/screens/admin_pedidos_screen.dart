import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

class AdminPedidosScreen extends StatelessWidget {
  const AdminPedidosScreen({super.key});

  Color _getColorEstado(String estado) {
    switch (estado?.toLowerCase()) {
      case 'completado': return Colors.green;
      case 'cancelado': return Colors.red;
      case 'enviado': return Colors.blue;
      case 'preparando': return Colors.orange;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo ?? Colors.grey[100],
      appBar: AppBar(
        title: const Text('📦 Pedidos'),
        backgroundColor: AppTheme.cafeOscuro,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('pedidos').orderBy('fecha', descending: true).snapshots(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('❌ Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No hay pedidos registrados'));

          final pedidos = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: pedidos.length,
            itemBuilder: (_, i) {
              final pedido = pedidos[i];
              final data = pedido.data() as Map<String, dynamic>;
              final fecha = (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now();
              final estado = data['estado'] as String? ?? 'pendiente';
              final total = (data['total'] as num?)?.toDouble() ?? 0.0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                child: ExpansionTile(
                  title: Text('Pedido #${pedido.id.substring(0, 6).toUpperCase()}'),
                  subtitle: Text('${DateFormat('dd/MM HH:mm').format(fecha)} • \$${total.toStringAsFixed(2)}'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                    child: Text(estado.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue)),
                  ),
                  children: [
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('📍 ${data['direccion_entrega'] ?? 'Sin dirección'}'),
                          Text('💳 ${data['nombre_metodo_pago'] ?? data['metodo_pago_tipo'] ?? 'N/A'}'),
                          const SizedBox(height: 12),
                          const Text('📦 Productos:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          
                          // Widget de detalles
                          _DetallesPedidoWidget(pedidoId: pedido.id),
                          
                          const SizedBox(height: 12),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Estado:', style: TextStyle(fontWeight: FontWeight.w500)),
                              DropdownButton<String>(
                                value: estado,
                                items: ['pendiente', 'preparando', 'enviado', 'completado', 'cancelado']
                                    .map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase())))
                                    .toList(),
                                onChanged: (val) async {
                                  if (val != null) {
                                    await FirebaseFirestore.instance.collection('pedidos').doc(pedido.id).update({'estado': val});
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 🔹 Widget para cargar detalles del pedido - CORREGIDO CON NULL SAFETY
class _DetallesPedidoWidget extends StatelessWidget {
  final String pedidoId;
  const _DetallesPedidoWidget({required this.pedidoId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance.collection('detallepedido').where('id_pedido', isEqualTo: pedidoId).get(),
      builder: (_, snap) {
        // ⏳ Cargando
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(strokeWidth: 2));
        }
        
        // ❌ Error
        if (snap.hasError) {
          debugPrint('❌ Error cargando detalles: ${snap.error}');
          return const Text('❌ Error al cargar productos', style: TextStyle(color: Colors.red, fontSize: 13));
        }
        
        // 📭 Sin datos
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          debugPrint('⚠️ No se encontraron detalles para pedido: $pedidoId');
          return const Text('⚠️ No hay productos registrados para este pedido.', style: TextStyle(color: Colors.orange, fontSize: 13));
        }

        final detalles = snap.data!.docs;
        debugPrint('✅ Se encontraron ${detalles.length} productos para pedido: $pedidoId');

        return Column(
          children: detalles.map((doc) {
            // ✅ Manejo seguro de datos del detalle
            final detData = doc.data();
            if (detData == null || detData is! Map<String, dynamic>) {
              debugPrint('⚠️ Datos inválidos en detallepedido');
              return const SizedBox.shrink();
            }
            
            final det = detData as Map<String, dynamic>;
            final idProd = det['id_producto']?.toString() ?? 'SIN_ID';
            final cantidad = det['cantidad'] ?? 1;
            final subtotal = (det['subtotal'] as num?)?.toDouble() ?? 0.0;

            debugPrint('🔍 Buscando producto con ID: $idProd');

            // 🔍 Obtener nombre del producto - CORREGIDO NULL SAFETY
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('productos').doc(idProd).get(),
              builder: (_, pSnap) {
                String nombre = 'Producto (ID: ${idProd.substring(0, idProd.length > 8 ? 8 : idProd.length)})';
                
                // ✅ CORRECCIÓN: Verificar null antes de acceder a pData
                if (pSnap.hasData) {
                  final pData = pSnap.data;
                  if (pData != null && pData is Map<String, dynamic>) {
                    nombre = pData['nombre'] ?? 'Sin nombre';
                    debugPrint('✅ Producto encontrado: $nombre');
                  }
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '• $cantidad x $nombre',
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '\$${subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                );
              },
            );
          }).toList(),
        );
      },
    );
  }
}