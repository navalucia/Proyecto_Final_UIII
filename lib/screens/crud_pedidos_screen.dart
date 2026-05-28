import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/pedido.dart';
import '../theme/app_theme.dart';

class CrudPedidosScreen extends StatefulWidget {
  const CrudPedidosScreen({super.key});
  @override State<CrudPedidosScreen> createState() => _CrudPedidosScreenState();
}

class _CrudPedidosScreenState extends State<CrudPedidosScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioId = TextEditingController();
  final _pagoId = TextEditingController();
  final _total = TextEditingController();
  final _notas = TextEditingController();
  String _estado = 'pendiente';
  String? _editId;
  final _db = FirebaseFirestore.instance.collection('pedidos');

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {
      'id_usuario': _usuarioId.text.trim(),
      'id_pago': _pagoId.text.trim(),
      'total': double.tryParse(_total.text) ?? 0.0,
      'estado': _estado,
      'notas_cliente': _notas.text.trim(),
      'fecha': FieldValue.serverTimestamp(),
    };
    _editId == null ? await _db.add(data) : await _db.doc(_editId).update(data);
    _limpiar();
  }

  void _editar(Pedido p) {
    _editId = p.id;
    _usuarioId.text = p.idUsuario;
    _pagoId.text = p.idMetodoPago;
    _total.text = p.total.toString();
    _estado = p.estado;
    _notas.text = p.notasCliente;
    setState(() {});
  }

  void _limpiar() {
    _editId = null;
    _formKey.currentState!.reset();
    _usuarioId.clear(); _pagoId.clear(); _total.clear(); _notas.clear();
    _estado = 'pendiente';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editId == null ? '➕ Nuevo Pedido' : '✏️ Editar Pedido')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field('ID Usuario', Icons.person, _usuarioId),
                    _spacer(),
                    _field('ID Pago', Icons.payment, _pagoId),
                    _spacer(),
                    _field('Total (\$)', Icons.attach_money, _total, TextInputType.number),
                    _spacer(),
                    DropdownButtonFormField<String>(
                      value: _estado,
                      items: ['pendiente', 'completado', 'cancelado']
                          .map((e) => DropdownMenuItem(value: e, child: Text(_capitalize(e))))
                          .toList(),
                      onChanged: (v) => setState(() => _estado = v!),
                      decoration: InputDecoration(
                        labelText: 'Estado',
                        prefixIcon: Icon(Icons.info, color: AppTheme.cafeMedio),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    _spacer(),
                    TextFormField(
                      controller: _notas,
                      decoration: InputDecoration(
                        labelText: 'Notas Cliente',
                        prefixIcon: Icon(Icons.note, color: AppTheme.cafeMedio),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      maxLines: 2,
                    ),
                    _spacer(),
                    Row(
                      children: [
                        Expanded(child: ElevatedButton.icon(
                          onPressed: _guardar,
                          icon: const Icon(Icons.save),
                          label: const Text('Guardar'),
                        )),
                        if (_editId != null) ...[
                          const SizedBox(width: 8),
                          IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: _limpiar),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _db.orderBy('fecha', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final pedidos = snapshot.data!.docs
                    .map((d) => Pedido.fromMap(d.id, d.data() as Map<String, dynamic>))
                    .toList();
                if (pedidos.isEmpty) return const Center(child: Text('No hay pedidos'));
                return ListView.builder(
                  itemCount: pedidos.length,
                  itemBuilder: (context, i) {
                    final p = pedidos[i];
                    final fecha = p.fecha != null 
                        ? DateFormat('dd/MM HH:mm').format(p.fecha!) 
                        : 'Sin fecha';
                    final color = p.estado == 'completado' ? Colors.green 
                        : p.estado == 'cancelado' ? Colors.red : Colors.orange;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: Icon(Icons.shopping_bag, color: color, size: 30),
                        title: Text('Pedido #${p.id.substring(0, 6)}', 
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('\$${p.total.toStringAsFixed(2)} • $fecha\n${p.notasCliente}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(_capitalize(p.estado), style: const TextStyle(fontSize: 10, color: Colors.white)),
                              backgroundColor: color,
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(icon: const Icon(Icons.edit, color: AppTheme.cafeMedio), onPressed: () => _editar(p)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _db.doc(p.id).delete()),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _spacer() => const SizedBox(height: 8);
  
  Widget _field(String label, IconData icon, TextEditingController ctrl, [TextInputType? type]) => 
    TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.cafeMedio),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      keyboardType: type,
      validator: (v) => v!.trim().isEmpty ? 'Obligatorio' : null,
    );
  
  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}