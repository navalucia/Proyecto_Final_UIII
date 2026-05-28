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
  final _url = TextEditingController();
  String? _editId;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {'nombre': _nombre.text.trim(), 'url_icono': _url.text.trim().isEmpty ? null : _url.text.trim()};
    _editId == null ? await _service.crear(Categoria(id: '', nombre: _nombre.text.trim(), urlIcono: data['url_icono'])) : await _service.actualizar(_editId!, data);
    _limpiar();
  }

  void _editar(Categoria c) {
    _editId = c.id;
    _nombre.text = c.nombre;
    _url.text = c.urlIcono ?? '';
    setState(() {});
  }

  void _limpiar() {
    _editId = null;
    _formKey.currentState!.reset();
    _nombre.clear();
    _url.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editId == null ? '➕ Categoría' : '✏️ Editar')),
      body: Column(
        children: [
          Card(margin: const EdgeInsets.all(12), child: Padding(padding: const EdgeInsets.all(12), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(controller: _nombre, decoration: InputDecoration(labelText: 'Nombre', prefixIcon: Icon(Icons.label, color: AppTheme.cafeMedio), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), validator: (v) => v!.isEmpty ? 'Requerido' : null),
            const SizedBox(height: 8),
            TextFormField(controller: _url, decoration: InputDecoration(labelText: 'URL Icono (opcional)', prefixIcon: Icon(Icons.image, color: AppTheme.cafeMedio), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), keyboardType: TextInputType.url),
            const SizedBox(height: 12),
            Row(children: [Expanded(child: ElevatedButton.icon(onPressed: _guardar, icon: const Icon(Icons.save), label: const Text('Guardar'))), if (_editId != null) ...[const SizedBox(width: 8), IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: _limpiar)]])
          ])))),
          Expanded(child: StreamBuilder<List<Categoria>>(stream: _service.stream(), builder: (_, s) {
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            if (s.data!.isEmpty) return const Center(child: Text('Sin categorías'));
            return ListView.builder(itemCount: s.data!.length, itemBuilder: (_, i) {
              final c = s.data![i];
              return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), child: ListTile(
                leading: Icon(Icons.folder, color: AppTheme.cafeMedio),
                title: Text(c.nombre),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.edit, color: AppTheme.cafeMedio), onPressed: () => _editar(c)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _service.eliminar(c.id)),
                ]),
              ));
            });
          }))
        ],
      ),
    );
  }
}