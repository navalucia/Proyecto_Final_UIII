import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritosService {
  final _db = FirebaseFirestore.instance;
  String get _userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  Stream<List<Map<String, dynamic>>> stream() {
    if (_userId.isEmpty) return Stream.value([]);
    return _db.collection('favoritos').where('user_id', isEqualTo: _userId).snapshots().map((snap) {
      return snap.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    });
  }

  Future<void> toggle(String productId, String nombre, double precio, String urlImagen) async {
    if (_userId.isEmpty) return;
    final q = await _db.collection('favoritos').where('user_id', isEqualTo: _userId).where('id_producto', isEqualTo: productId).limit(1).get();
    if (q.docs.isNotEmpty) {
      await q.docs.first.reference.delete();
    } else {
      await _db.collection('favoritos').add({
        'user_id': _userId, 'id_producto': productId, 'nombre': nombre,
        'precio': precio, 'url_imagen': urlImagen
      });
    }
  }

  Future<bool> existe(String productId) async {
    if (_userId.isEmpty) return false;
    final q = await _db.collection('favoritos').where('user_id', isEqualTo: _userId).where('id_producto', isEqualTo: productId).limit(1).get();
    return q.docs.isNotEmpty;
  }
}