import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

class UserOrdersScreen extends StatelessWidget {
  const UserOrdersScreen({super.key});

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
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppTheme.cafeFondo ?? Colors.grey[100],
        appBar: AppBar(
          title: const Text('📦 Mis Pedidos'),
          backgroundColor: AppTheme.cafeOscuro,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('Debes iniciar sesión')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.cafeFondo ?? Colors.grey[100],
      appBar: AppBar(
        title: const Text('📦 Mis Pedidos'),
        backgroundColor: AppTheme.cafeOscuro,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('pedidos')
            .where('id_usuario', isEqualTo: user.uid)
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (_, snapshot) {
          // ⏳ Cargando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio));
          }
          
          // ❌ Error
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            );
          }
          
          // 📭 Sin datos
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.cafeCrema ?? Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shopping_bag_outlined, size: 64, color: AppTheme.cafeMedio),
                  ),
                  const SizedBox(height: 24),
                  const Text('No has realizado pedidos aún', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.restaurant_menu),
                    label: const Text('Ver Menú'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.cafeMedio),
                  ),
                ],
              ),
            );
          }

          final pedidos = snapshot.data!.docs;

          // 📊 Estadísticas
          final totalPedidos = pedidos.length;
          final totalGastado = pedidos.fold<double>(0, (sum, p) {
            final data = p.data() as Map<String, dynamic>;
            return sum + ((data['total'] as num?)?.toDouble() ?? 0.0);
          });
          final pedidosCompletados = pedidos.where((p) {
            final data = p.data() as Map<String, dynamic>;
            return data['estado'] == 'completado';
          }).length;

          return Column(
            children: [
              // 📊 Resumen
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(child: _statMini('📦', '$totalPedidos', 'Pedidos', Colors.blue)),
                    const SizedBox(width: 8),
                    Expanded(child: _statMini('💰', '\$${totalGastado.toStringAsFixed(0)}', 'Gastado', AppTheme.cafeMedio ?? Colors.brown)),
                    const SizedBox(width: 8),
                    Expanded(child: _statMini('✅', '$pedidosCompletados', 'Completados', Colors.green)),
                  ],
                ),
              ),
              const Divider(height: 1),
              
              // 📋 Lista
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: pedidos.length,
                  itemBuilder: (_, i) {
                    final pedido = pedidos[i];
                    final data = pedido.data() as Map<String, dynamic>;
                    final fecha = (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now();
                    final estado = data['estado'] as String? ?? 'pendiente';
                    final total = (data['total'] as num?)?.toDouble() ?? 0.0;
                    final metodoPago = data['nombre_metodo_pago'] ?? data['metodo_pago_tipo'] ?? 'N/A';
                    final direccion = data['direccion_entrega'] ?? 'No especificada';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: _getColorEstado(estado),
                          child: Icon(Icons.shopping_bag, color: Colors.white, size: 20),
                        ),
                        title: Text('Pedido #${pedido.id.substring(0, 8).toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const SizedBox(height: 4),
                          Text('${DateFormat('dd/MM HH:mm').format(fecha)}'),
                          Text(metodoPago, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                        ]),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('\$${total.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: _getColorEstado(estado).withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                              child: Text(estado.toUpperCase(), style: TextStyle(fontSize: 10, color: _getColorEstado(estado), fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        children: [
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text('📍 $direccion', style: const TextStyle(fontSize: 13))),
                                ]),
                                const SizedBox(height: 12),
                                const Text('Productos:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const SizedBox(height: 8),
                                
                                // ✅ Widget de detalles corregido
                                _DetallesPedidoWidget(pedidoId: pedido.id),
                                
                                const SizedBox(height: 12),
                                const Divider(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('\$${total.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _statMini(String icon, String valor, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.3))),
      child: Column(children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 4),
        Text(valor, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
      ]),
    );
  }
}

// 🔹 Widget de detalles - CORREGIDO CON NULL SAFETY
class _DetallesPedidoWidget extends StatelessWidget {
  final String pedidoId;
  const _DetallesPedidoWidget({required this.pedidoId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance.collection('detallepedido').where('id_pedido', isEqualTo: pedidoId).get(),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(strokeWidth: 2));
        }
        if (snap.hasError || !snap.hasData || snap.data!.docs.isEmpty) {
          return const Text('⚠️ Sin productos', style: TextStyle(color: Colors.orange, fontSize: 13));
        }

        return Column(
          children: snap.data!.docs.map((doc) {
            final detData = doc.data();
            if (detData == null || detData is! Map<String, dynamic>) return const SizedBox.shrink();
            
            final det = detData as Map<String, dynamic>;
            final idProd = det['id_producto']?.toString() ?? 'SIN_ID';
            final cantidad = det['cantidad'] ?? 1;
            final subtotal = (det['subtotal'] as num?)?.toDouble() ?? 0.0;

            // ✅ CORRECCIÓN PRINCIPAL - Null safety al acceder a pData
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('productos').doc(idProd).get(),
              builder: (_, pSnap) {
                String nombre = 'Producto';
                
                // ✅ Verificación segura de null antes de acceder con []
                if (pSnap.hasData) {
                  final pData = pSnap.data;
                  if (pData != null && pData is Map<String, dynamic>) {
                    nombre = pData['nombre'] as String? ?? 'Sin nombre';
                  }
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('• $cantidad x $nombre', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)),
                      Text('\$${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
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