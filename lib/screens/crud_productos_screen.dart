import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';

class CrudProductosScreen extends StatefulWidget {
  const CrudProductosScreen({super.key});
  @override State<CrudProductosScreen> createState() => _CrudProductosScreenState();
}

class _CrudProductosScreenState extends State<CrudProductosScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _desc = TextEditingController();
  final _precio = TextEditingController();
  final _catId = TextEditingController();
  final _url = TextEditingController();
  bool _disp = true;
  String? _editId;
  final _db = FirebaseFirestore.instance.collection('productos');

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {'nombre':_nombre.text.trim(),'descripcion':_desc.text.trim(),'precio':double.tryParse(_precio.text)??0.0,'categoria_id':_catId.text.trim(),'url_imagen':_url.text.trim().isEmpty?null:_url.text.trim(),'disponible':_disp};
    if (_editId == null) await _db.add(data); else await _db.doc(_editId).update(data);
    _limpiar();
  }

  void _editar(Producto p) {
    _editId = p.id; _nombre.text = p.nombre; _desc.text = p.descripcion; _precio.text = p.precio.toString(); _catId.text = p.categoriaId; _url.text = p.urlImagen; _disp = p.disponible; setState(() {});
  }

  void _limpiar() {
    _editId = null; _formKey.currentState!.reset(); _nombre.clear(); _desc.clear(); _precio.clear(); _catId.clear(); _url.clear(); _disp = true; setState(() {});
  }

  Widget _spacer() => const SizedBox(height: 8); // ← FUNCIÓN AGREGADA

  Widget _field(String label, IconData icon, TextEditingController ctrl, {TextInputType? keyboardType, int maxLines = 1}) {
    return TextFormField(controller: ctrl, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: AppTheme.cafeMedio), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), keyboardType: keyboardType, maxLines: maxLines, validator: (v) => v!.trim().isEmpty ? 'Requerido' : null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editId == null ? '➕ Producto' : '✏️ Editar')),
      body: Column(children: [
        Card(margin: const EdgeInsets.all(12), child: Padding(padding: const EdgeInsets.all(12), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: CircleAvatar(radius:35, backgroundColor:AppTheme.cafeClaro, backgroundImage: _url.text.isNotEmpty?CachedNetworkImageProvider(_url.text):null, child: _url.text.isEmpty?const Icon(Icons.coffee,size:35,color:AppTheme.cafeMedio):null)),
          const SizedBox(height:12),
          _field('Nombre', Icons.coffee, _nombre), _spacer(),
          _field('Descripción', Icons.description, _desc, maxLines: 2), _spacer(),
          _field('Precio', Icons.attach_money, _precio, keyboardType: TextInputType.number), _spacer(),
          _field('ID Categoría', Icons.category, _catId), _spacer(),
          _field('URL Imagen', Icons.image, _url, keyboardType: TextInputType.url), _spacer(),
          Row(children: [const Text('Disponible:'), const SizedBox(width:8), Switch(value:_disp, onChanged:(v)=>setState(()=>_disp=v))]), _spacer(),
          Row(children: [Expanded(child: ElevatedButton.icon(onPressed:_guardar, icon:const Icon(Icons.save), label:const Text('Guardar'))), if(_editId!=null)...[const SizedBox(width:8), IconButton(icon:const Icon(Icons.cancel,color:Colors.red), onPressed:_limpiar)]])
        ])))),
        Expanded(child: StreamBuilder<QuerySnapshot>(stream: _db.snapshots(), builder: (_, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final items = s.data!.docs.map((d)=>Producto.fromMap(d.id, d.data() as Map<String,dynamic>)).toList();
          if (items.isEmpty) return const Center(child: Text('Sin productos'));
          return ListView.builder(itemCount: items.length, itemBuilder: (_, i) {
            final p = items[i];
            return Card(margin: const EdgeInsets.symmetric(horizontal:12, vertical:4), child: ListTile(
              leading: CircleAvatar(backgroundImage: p.urlImagen.isNotEmpty?CachedNetworkImageProvider(p.urlImagen):null, backgroundColor: AppTheme.cafeClaro, child: p.urlImagen.isEmpty?const Icon(Icons.coffee,color:AppTheme.cafeMedio):null),
              title: Text(p.nombre), subtitle: Text('\$${p.precio}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon:const Icon(Icons.edit,color:AppTheme.cafeMedio), onPressed:()=>_editar(p)), IconButton(icon:const Icon(Icons.delete,color:Colors.red), onPressed:()=>_db.doc(p.id).delete())]),
            ));
          });
        }))
      ]),
    );
  } // ← LLAVE DE CIERRE DE build()
} // ← LLAVE DE CIERRE DE _CrudProductosScreenState