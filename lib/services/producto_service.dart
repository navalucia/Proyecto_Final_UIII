import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';

class ProductoService {
  final _db = FirebaseFirestore.instance.collection('productos');

  Stream<List<Producto>> stream({String? categoriaId, bool? destacado}) {
    Query query = _db.where('disponible', isEqualTo: true);
    if (categoriaId != null) query = query.where('categoria_id', isEqualTo: categoriaId);
    if (destacado != null) query = query.where('destacado', isEqualTo: destacado);
    return query.snapshots().map(
      (s) => s.docs.map((d) => Producto.fromMap(d.id, d.data() as Map<String, dynamic>)).toList()
    );
  }

  Future<String> crear(Producto p) async {
    final ref = await _db.add(p.toMap());
    return ref.id;
  }

  Future<void> actualizar(String id, Map<String, dynamic> data) => _db.doc(id).update(data);
  Future<void> eliminar(String id) => _db.doc(id).delete();
  Future<Producto?> getById(String id) async {
    final doc = await _db.doc(id).get();
    return doc.exists ? Producto.fromMap(doc.id, doc.data()!) : null;
  }
}