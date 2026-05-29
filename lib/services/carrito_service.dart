import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CarritoService {
  final _db = FirebaseFirestore.instance;
  String get _userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  Stream<List<Map<String, dynamic>>> stream() {
    if (_userId.isEmpty) return Stream.value([]);
    return _db.collection('carrito').where('user_id', isEqualTo: _userId).snapshots().map((snap) {
      return snap.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    });
  }

  Future<void> agregar(String productId, String nombre, double precio, String urlImagen) async {
    if (_userId.isEmpty) return;
    final q = await _db.collection('carrito').where('user_id', isEqualTo: _userId).where('id_producto', isEqualTo: productId).limit(1).get();
    if (q.docs.isNotEmpty) {
      await q.docs.first.reference.update({'cantidad': FieldValue.increment(1)});
    } else {
      await _db.collection('carrito').add({
        'user_id': _userId, 
        'id_producto': productId, 
        'nombre': nombre,
        'precio': precio, 
        'url_imagen': urlImagen, 
        'cantidad': 1
      });
    }
  }

    Future<void> actualizar(String docId, int cantidad) async {
        if (cantidad <= 0) return eliminar(docId);
        await _db.collection('carrito').doc(docId).update({'cantidad': cantidad});
    }

  Future<void> eliminar(String docId) async {
    await _db.collection('carrito').doc(docId).delete();
  }

  Future<void> limpiar() async {
    final snap = await _db.collection('carrito').where('user_id', isEqualTo: _userId).get();
    final batch = _db.batch();
    for (var d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  Future<double> total() async {
    final snap = await _db.collection('carrito').where('user_id', isEqualTo: _userId).get();
    double suma = 0.0;
    for (var doc in snap.docs) {
      final data = doc.data();
      final precio = (data['precio'] as num?)?.toDouble() ?? 0.0;
      final cantidad = (data['cantidad'] as num?)?.toInt() ?? 0;
      suma += precio * cantidad;
    }
    return suma;
  }
}