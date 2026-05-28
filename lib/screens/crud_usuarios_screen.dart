import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario.dart';
import '../services/usuario_service.dart';
import '../theme/app_theme.dart';

class CrudUsuariosScreen extends StatefulWidget {
  const CrudUsuariosScreen({super.key});
  @override State<CrudUsuariosScreen> createState() => _CrudUsuariosScreenState();
}

class _CrudUsuariosScreenState extends State<CrudUsuariosScreen> {
  final _service = UsuarioService();
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _telefono = TextEditingController();
  final _url = TextEditingController();
  String? _editId;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {
      'nombre': _nombre.text.trim(),
      'email': _email.text.trim(),
      'telefono': _telefono.text.trim(),
      'url_foto': _url.text.trim().isEmpty ? null : _url.text.trim(),
    };
    if (_editId == null) {
      await FirebaseFirestore.instance.collection('usuarios').add({...data, 'rol': 'cliente'});
    } else {
      await _service.actualizar(_editId!, data);
    }
    _limpiar();
  }

  void _editar(Usuario u) {
    _editId = u.id;
    _nombre.text = u.nombre;
    _email.text = u.email;
    _telefono.text = u.telefono;
    _url.text = u.urlFoto ?? '';
    setState(() {});
  }

  void _limpiar() {
    _editId = null;
    _formKey.currentState!.reset();
    _nombre.clear(); _email.clear(); _telefono.clear(); _url.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editId == null ? '➕ Agregar Usuario' : '✏️ Editar Usuario')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _field('Nombre', Icons.person, _nombre),
                    _field('Email', Icons.email, _email, TextInputType.emailAddress),
                    _field('Teléfono', Icons.phone, _telefono, TextInputType.phone),
                    _field('URL Foto (opcional)', Icons.image, _url, TextInputType.url),
                    const SizedBox(height: 12),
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
            child: StreamBuilder<List<Usuario>>(
              stream: _service.stream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final users = snapshot.data!;
                if (users.isEmpty) return const Center(child: Text('No hay usuarios registrados'));
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final u = users[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: u.urlFoto != null && u.urlFoto!.isNotEmpty 
                              ? CachedNetworkImageProvider(u.urlFoto!) 
                              : null,
                          backgroundColor: AppTheme.cafeClaro,
                          child: u.urlFoto == null || u.urlFoto!.isEmpty 
                              ? const Icon(Icons.person, color: AppTheme.cafeMedio) 
                              : null,
                        ),
                        title: Text(u.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${u.email}\n${u.telefono}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: AppTheme.cafeMedio), onPressed: () => _editar(u)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _service.eliminar(u.id)),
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

  Widget _field(String label, IconData icon, TextEditingController ctrl, [TextInputType? type]) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.cafeMedio),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      keyboardType: type,
      validator: (v) => v!.trim().isEmpty ? 'Obligatorio' : null,
    ),
  );
}