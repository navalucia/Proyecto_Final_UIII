import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/pedido.dart';
import '../services/pedido_service.dart';
import '../theme/app_theme.dart';
import 'admin_order_detail_screen.dart';

class AdminPedidosScreen extends StatelessWidget {
  const AdminPedidosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final _service = PedidoService();

    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('📦 Pedidos')),
      body: StreamBuilder<List<Pedido>>(
        stream: _service.streamAdmin(),
        builder: (_, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio));
          final pedidos = s.data!;
          if (pedidos.isEmpty) return const Center(child: Text('No hay pedidos', style: TextStyle(color: AppTheme.cafeOscuro)));
          return ListView.builder(
            itemCount: pedidos.length,
            itemBuilder: (_, i) {
              final p = pedidos[i];
              final fecha = p.fecha != null ? DateFormat('dd/MM HH:mm').format(p.fecha!) : 'Sin fecha';
              final color = {'completado': Colors.green, 'cancelado': Colors.red, 'enviado': Colors.blue, 'preparando': Colors.orange}[p.estado] ?? Colors.grey;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ExpansionTile(
                  leading: Icon(Icons.shopping_bag, color: color, size: 30),
                  title: Text('Pedido #${p.id.substring(0,6)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('\$${p.total.toStringAsFixed(2)} • $fecha'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('👤 Usuario ID: ${p.idUsuario}', style: const TextStyle(fontWeight: FontWeight.w500)),
                          Text('💳 Pago ID: ${p.idMetodoPago}', style: const TextStyle(fontWeight: FontWeight.w500)),
                          if (p.direccionEntrega != null) Text('📍 Entrega: ${p.direccionEntrega}', style: TextStyle(color: Colors.grey[700])),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Text('Estado: ', style: TextStyle(fontWeight: FontWeight.bold)),
                            DropdownButton<String>(
                              value: p.estado,
                              items: ['pendiente', 'preparando', 'enviado', 'completado', 'cancelado'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (v) => _service.actualizarEstado(p.id, v!),
                              underline: const SizedBox(),
                            ),
                          ]),
                          const SizedBox(height: 8),
                          Text('📝 Notas: ${p.notasCliente.isNotEmpty ? p.notasCliente : 'Sin notas'}'),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminOrderDetailScreen(idPedido: p.id, pedido: p))),
                            icon: const Icon(Icons.list_alt),
                            label: const Text('Ver Productos'),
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