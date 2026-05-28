import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/detallepedido.dart';

class DetallePedidoService {
  final _db = FirebaseFirestore.instance.collection('detallepedido');

  Future<String> crear(DetallePedido d) async {
    final docRef = await _db.add(d.toMap());
    return docRef.id;
  }

  Stream<List<DetallePedido>> stream() {
    return _db.snapshots().map((snap) =>
      snap.docs.map((d) => DetallePedido.fromMap(d.id, d.data() as Map<String, dynamic>)).toList()
    );
  }

  // Útil para filtrar detalles por pedido específico
  Stream<List<DetallePedido>> streamPorPedido(String idPedido) {
    return _db.where('id_pedido', isEqualTo: idPedido).snapshots().map((snap) =>
      snap.docs.map((d) => DetallePedido.fromMap(d.id, d.data() as Map<String, dynamic>)).toList()
    );
  }

  Future<void> actualizar(String id, Map<String, dynamic> data) => _db.doc(id).update(data);
  Future<void> eliminar(String id) => _db.doc(id).delete();
}