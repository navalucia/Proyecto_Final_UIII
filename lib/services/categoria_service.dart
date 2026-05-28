import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/categoria.dart';

class CategoriaService {
  final _db = FirebaseFirestore.instance.collection('categorias');

  Stream<List<Categoria>> stream() => _db.snapshots().map(
    (s) => s.docs.map((d) => Categoria.fromMap(d.id, d.data() as Map<String, dynamic>)).toList()
  );

  Future<String> crear(Categoria c) async {
    final ref = await _db.add(c.toMap());
    return ref.id;
  }

  Future<void> actualizar(String id, Map<String, dynamic> data) => _db.doc(id).update(data);
  Future<void> eliminar(String id) => _db.doc(id).delete();
}