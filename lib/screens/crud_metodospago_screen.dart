import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/metodopago.dart';
import '../theme/app_theme.dart';

class CrudMetodosPagoScreen extends StatefulWidget {
  const CrudMetodosPagoScreen({super.key});
  @override State<CrudMetodosPagoScreen> createState() => _CrudMetodosPagoScreenState();
}

class _CrudMetodosPagoScreenState extends State<CrudMetodosPagoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  String _estado = 'activo'; // ✅ String, NO bool
  String? _editId;
  final _db = FirebaseFirestore.instance.collection('metodospago');

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'nombre': _nombreCtrl.text.trim(),
      'estado': _estado, // ✅ Guarda "activo" o "inactivo" (String)
    };

    try {
      if (_editId == null) {
        await _db.add(data);
      } else {
        await _db.doc(_editId).update(data);
      }
      _limpiar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Método de pago guardado'), backgroundColor: AppTheme.cafeMedio),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _editar(MetodoPago m) {
    _editId = m.id;
    _nombreCtrl.text = m.nombre;
    _estado = m.estado; // ✅ Carga el estado como String
    setState(() {});
  }

  void _limpiar() {
    _editId = null;
    _formKey.currentState!.reset();
    _nombreCtrl.clear();
    _estado = 'activo'; // ✅ Reset a "activo"
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: Text(_editId == null ? '➕ Método Pago' : '✏️ Editar')),
      body: Column(
        children: [
          // 📝 FORMULARIO
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Campo: Nombre
                    TextFormField(
                      controller: _nombreCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.payment, color: AppTheme.cafeMedio),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 12),

                    // ✅ Campo: Estado (Dropdown, NO Switch)
                    DropdownButtonFormField<String>(
                      value: _estado,
                      decoration: InputDecoration(
                        labelText: 'Estado',
                        prefixIcon: Icon(Icons.toggle_on, color: AppTheme.cafeMedio),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'activo', child: Row(children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 18),
                          SizedBox(width: 8),
                          Text('Activo'),
                        ])),
                        DropdownMenuItem(value: 'inactivo', child: Row(children: [
                          Icon(Icons.cancel, color: Colors.grey, size: 18),
                          SizedBox(width: 8),
                          Text('Inactivo'),
                        ])),
                      ],
                      onChanged: (value) => setState(() => _estado = value!), // ✅ String
                      validator: (v) => v == null ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 12),

                    // Botón: Guardar
                    ElevatedButton.icon(
                      onPressed: _guardar,
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    if (_editId != null) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _limpiar,
                        icon: const Icon(Icons.cancel, color: Colors.red),
                        label: const Text('Cancelar', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // 📋 LISTA DE MÉTODOS DE PAGO
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _db.snapshots(),
              builder: (_, s) {
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                final items = s.data!.docs
                    .map((d) => MetodoPago.fromMap(d.id, d.data() as Map<String, dynamic>))
                    .toList();
                if (items.isEmpty) return const Center(child: Text('Sin métodos de pago', style: TextStyle(color: AppTheme.cafeOscuro)));
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final p = items[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: Icon(
                          p.estado == 'activo' ? Icons.credit_card : Icons.credit_card_off,
                          color: p.estado == 'activo' ? AppTheme.cafeMedio : Colors.grey,
                          size: 30,
                        ),
                        title: Text(p.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(p.estado == 'activo' ? '✅ Visible' : '❌ Oculto'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ✅ Chip de estado
                            Chip(
                              label: Text(p.estado, style: const TextStyle(fontSize: 11, color: Colors.white)),
                              backgroundColor: p.estado == 'activo' ? Colors.green : Colors.grey,
                              labelStyle: const TextStyle(fontSize: 11),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: AppTheme.cafeMedio),
                              onPressed: () => _editar(p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmarEliminar(p.id),
                            ),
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

  void _confirmarEliminar(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('🗑️ Eliminar método de pago'),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _db.doc(id).delete();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }
}