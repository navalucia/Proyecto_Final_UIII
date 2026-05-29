import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';
import '../models/categoria.dart';
import '../theme/app_theme.dart';

class CrudProductosScreen extends StatefulWidget {
  const CrudProductosScreen({super.key});
  @override State<CrudProductosScreen> createState() => _CrudProductosScreenState();
}

class _CrudProductosScreenState extends State<CrudProductosScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();

  bool _disponible = true;
  String? _editId;
  String? _selectedCatId;
  String? _selectedCatName;
  List<Categoria> _categorias = [];
  bool _loadingCats = true;

  final _db = FirebaseFirestore.instance.collection('productos');

  @override
  void initState() {
    super.initState();
    _loadCategorias();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCategorias() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('categorias')
          .where('activo', isEqualTo: true)
          .get();
      setState(() {
        _categorias = snap.docs.map((d) => Categoria.fromMap(d.id, d.data())).toList();
        _loadingCats = false;
      });
    } catch (_) {
      setState(() => _loadingCats = false);
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCatId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Selecciona una categoría')));
      return;
    }

    final data = {
      'nombre': _nombreCtrl.text.trim(),
      'categoria': _selectedCatName,
      'id_categorias': _selectedCatId,
      'precio': int.tryParse(_precioCtrl.text) ?? 0,
      'url_imagen': _urlCtrl.text.trim().isEmpty ? null : _urlCtrl.text.trim(),
      'disponible': _disponible,
    };

    if (_editId == null) {
      await _db.add(data);
    } else {
      await _db.doc(_editId).update(data);
    }
    _limpiar();
  }

  void _editar(Producto p) {
    _editId = p.id;
    _nombreCtrl.text = p.nombre;
    _precioCtrl.text = p.precio.toString();
    _urlCtrl.text = p.urlImagen;
    _selectedCatId = p.idCategorias;
    _selectedCatName = p.categoria;
    _disponible = p.disponible;
    setState(() {});
  }

  void _limpiar() {
    _editId = null;
    _formKey.currentState!.reset();
    _nombreCtrl.clear();
    _precioCtrl.clear();
    _urlCtrl.clear();
    _selectedCatId = null;
    _selectedCatName = null;
    _disponible = true;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: Text(_editId == null ? '➕ Nuevo Producto' : '✏️ Editar')),
      body: Column(
        children: [
          // 📝 FORMULARIO
          Expanded(
            flex: 5,
            child: Card(
              margin: const EdgeInsets.all(12),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Vista previa imagen
                      Center(
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: AppTheme.cafeClaro,
                          backgroundImage: _urlCtrl.text.isNotEmpty ? CachedNetworkImageProvider(_urlCtrl.text) : null,
                          child: _urlCtrl.text.isEmpty ? const Icon(Icons.coffee, size: 40, color: AppTheme.cafeMedio) : null,
                        ),
                      ),
                      const SizedBox(height: 12),

                      _field('Nombre', Icons.coffee, _nombreCtrl),
                      _spacer(),
                      Row(children: [
                        Expanded(child: _field('Precio (\$)', Icons.attach_money, _precioCtrl, TextInputType.number)),
                      ]),
                      _spacer(),

                      // ✅ DROPDOWN DE CATEGORÍAS
                      _loadingCats
                          ? const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
                          : _categorias.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    '⚠️ No hay categorías activas. Créalas primero en "Categorías".',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.orange[700]),
                                  ),
                                )
                              : DropdownButtonFormField<String>(
                                  value: _selectedCatId,
                                  decoration: InputDecoration(
                                    labelText: 'Categoría *',
                                    prefixIcon: Icon(Icons.category, color: AppTheme.cafeMedio),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    filled: true,
                                    fillColor: Colors.white,
                                  ),
                                  hint: const Text('Selecciona categoría'),
                                  items: _categorias
                                      .map((c) => DropdownMenuItem(
                                            value: c.id,
                                            child: Row(children: [
                                              Icon(Icons.folder, size: 16, color: AppTheme.cafeMedio),
                                              const SizedBox(width: 6),
                                              Text(c.nombre),
                                            ]),
                                          ))
                                      .toList(),
                                  onChanged: (val) => setState(() {
                                    _selectedCatId = val;
                                    _selectedCatName = _categorias.firstWhere((c) => c.id == val).nombre;
                                  }),
                                  validator: (v) => v == null ? 'Obligatorio' : null,
                                ),
                      _spacer(),

                      _field('URL Imagen (web)', Icons.image, _urlCtrl, TextInputType.url),
                      _spacer(),

                      Row(children: [
                        const Text('Disponible', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Switch(value: _disponible, activeColor: AppTheme.cafeMedio, onChanged: (v) => setState(() => _disponible = v)),
                      ]),
                      _spacer(),

                      Row(children: [
                        Expanded(child: ElevatedButton.icon(onPressed: _guardar, icon: const Icon(Icons.save), label: const Text('Guardar'))),
                        if (_editId != null) ...[const SizedBox(width: 8), IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: _limpiar)],
                      ]),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 📋 LISTA DE PRODUCTOS
          Expanded(
            flex: 5,
            child: StreamBuilder<QuerySnapshot>(
              stream: _db.snapshots(),
              builder: (_, s) {
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                final productos = s.data!.docs.map((d) => Producto.fromMap(d.id, d.data() as Map<String, dynamic>)).toList();
                if (productos.isEmpty) return const Center(child: Text('Sin productos registrados'));
                return ListView.builder(
                  itemCount: productos.length,
                  itemBuilder: (_, i) {
                    final p = productos[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: p.urlImagen.isNotEmpty ? CachedNetworkImageProvider(p.urlImagen) : null,
                          backgroundColor: AppTheme.cafeClaro,
                          child: p.urlImagen.isEmpty ? const Icon(Icons.coffee, color: AppTheme.cafeMedio) : null,
                        ),
                        title: Text(p.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${p.categoria} • \$${p.precio}'), // ✅ ELIMINADO: Stock
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!p.disponible) const Chip(label: Text('Oculto', style: TextStyle(fontSize: 10)), backgroundColor: Colors.grey, labelStyle: TextStyle(color: Colors.white)),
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

  Widget _field(String label, IconData icon, TextEditingController ctrl, [TextInputType? type]) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 0),
        child: TextFormField(
          controller: ctrl,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: AppTheme.cafeMedio),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.white,
          ),
          keyboardType: type,
          validator: (v) => v!.trim().isEmpty ? 'Obligatorio' : null,
        ),
      );
}