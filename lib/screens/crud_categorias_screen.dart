import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/categoria.dart';
import '../services/categoria_service.dart';
import '../theme/app_theme.dart';

class CrudCategoriasScreen extends StatefulWidget {
  const CrudCategoriasScreen({super.key});
  @override State<CrudCategoriasScreen> createState() => _CrudCategoriasScreenState();
}

class _CrudCategoriasScreenState extends State<CrudCategoriasScreen> {
  final _service = CategoriaService();
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  bool _activo = true;  // ✅ Nuevo campo: estado activo/inactivo
  String? _editId;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    
    // ✅ Datos a guardar: nombre + activo
    final data = {
      'nombre': _nombre.text.trim(),
      'activo': _activo,
    };
    
    if (_editId == null) {
      // Crear nueva categoría
      await _service.crear(Categoria(id: '', nombre: _nombre.text.trim(), activo: _activo));
    } else {
      // Actualizar categoría existente
      await _service.actualizar(_editId!, data);
    }
    _limpiar();
  }

  void _editar(Categoria c) {
    _editId = c.id;
    _nombre.text = c.nombre;
    _activo = c.activo ?? true;  // ✅ Cargar estado activo
    setState(() {});
  }

  void _limpiar() {
    _editId = null;
    _formKey.currentState!.reset();
    _nombre.clear();
    _activo = true;  // ✅ Resetear a activo por defecto
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editId == null ? '➕ Categoría' : '✏️ Editar')),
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
                      controller: _nombre,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.label, color: AppTheme.cafeMedio),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 12),
                    
                    // ✅ Campo: Activo (Switch)
                    Row(
                      children: [
                        Icon(Icons.toggle_on, color: _activo ? AppTheme.cafeMedio : Colors.grey, size: 28),
                        const SizedBox(width: 8),
                        Text('Activo', style: TextStyle(fontSize: 16, color: AppTheme.textoNegro)),
                        const Spacer(),
                        Switch(
                          value: _activo,
                          activeColor: AppTheme.cafeMedio,
                          onChanged: (value) => setState(() => _activo = value),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Botones: Guardar / Cancelar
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
                            tooltip: 'Cancelar edición',
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // 📋 LISTA DE CATEGORÍAS
          Expanded(
            child: StreamBuilder<List<Categoria>>(
              stream: _service.stream(),
              builder: (_, s) {
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                if (s.data!.isEmpty) return const Center(child: Text('Sin categorías', style: TextStyle(color: AppTheme.cafeOscuro)));
                
                return ListView.builder(
                  itemCount: s.data!.length,
                  itemBuilder: (_, i) {
                    final c = s.data![i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: Icon(
                          c.activo == true ? Icons.check_circle : Icons.cancel,
                          color: c.activo == true ? Colors.green : Colors.grey,
                        ),
                        title: Text(
                          c.nombre,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: c.activo == true ? AppTheme.textoNegro : Colors.grey,
                            decoration: c.activo == false ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(c.activo == true ? '✅ Visible en menú' : '❌ Oculto'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ✅ Toggle rápido de activo/inactivo
                            Switch(
                              value: c.activo ?? true,
                              activeColor: AppTheme.cafeMedio,
                              onChanged: (v) => _service.actualizar(c.id, {'activo': v}),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: AppTheme.cafeMedio),
                              onPressed: () => _editar(c),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _service.eliminar(c.id),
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