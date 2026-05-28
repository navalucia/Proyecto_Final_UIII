import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario.dart';

class UsuarioService {
  final _db = FirebaseFirestore.instance.collection('usuarios');

  Stream<List<Usuario>> stream() => _db.snapshots().map(
    (s) => s.docs.map((d) => Usuario.fromMap(d.id, d.data() as Map<String, dynamic>)).toList()
  );

  Future<void> crear(Usuario u) => _db.doc(u.id).set(u.toMap());
  Future<void> actualizar(String id, Map<String, dynamic> data) => _db.doc(id).update(data);
  Future<void> eliminar(String id) => _db.doc(id).delete();
  Future<Usuario?> getById(String id) async {
    final doc = await _db.doc(id).get();
    return doc.exists ? Usuario.fromMap(doc.id, doc.data()!) : null;
  }
}