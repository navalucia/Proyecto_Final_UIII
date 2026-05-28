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
  final _nombre = TextEditingController();
  String _estado = 'activo';
  String? _editId;
  final _db = FirebaseFirestore.instance.collection('metodospago');

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {'nombre': _nombre.text.trim(), 'estado': _estado};
    if (_editId == null) {
      await _db.add(data);
    } else {
      await _db.doc(_editId).update(data);
    }
    _limpiar();
  }

  void _editar(MetodoPago m) {
    _editId = m.id;
    _nombre.text = m.nombre;
    _estado = m.estado;
    setState(() {});
  }

  void _limpiar() {
    _editId = null;
    _formKey.currentState!.reset();
    _nombre.clear();
    _estado = 'activo';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editId == null ? '➕ Método Pago' : '✏️ Editar')),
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
                    TextFormField(
                      controller: _nombre,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.payment, color: AppTheme.cafeMedio),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _estado,
                      items: ['activo', 'inactivo']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => setState(() => _estado = v!),
                      decoration: InputDecoration(
                        labelText: 'Estado',
                        prefixIcon: Icon(Icons.toggle_on, color: AppTheme.cafeMedio),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _guardar,
                            icon: const Icon(Icons.save),
                            label: const Text('Guardar'),
                          ),
                        ),
                        if (_editId != null) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.cancel, color: Colors.red),
                            onPressed: _limpiar,
                          ),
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
              stream: _db.snapshots(),
              builder: (_, s) {
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                final items = s.data!.docs
                    .map((d) => MetodoPago.fromMap(d.id, d.data() as Map<String, dynamic>))
                    .toList();
                if (items.isEmpty) return const Center(child: Text('Sin métodos'));
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final p = items[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: Icon(Icons.credit_card, color: AppTheme.cafeMedio),
                        title: Text(p.nombre),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(p.estado),
                              backgroundColor: p.estado == 'activo' ? Colors.green.shade100 : Colors.red.shade100,
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: AppTheme.cafeMedio),
                              onPressed: () => _editar(p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _db.doc(p.id).delete(),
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
}