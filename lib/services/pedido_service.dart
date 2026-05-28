import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pedido.dart' show Pedido;
import '../models/detallepedido.dart' show DetallePedido;

class PedidoService {
  final _db = FirebaseFirestore.instance.collection('pedidos');
  final _detalleDb = FirebaseFirestore.instance.collection('detallepedido');

  Stream<List<Pedido>> streamAdmin() {
    return _db.orderBy('fecha', descending: true).snapshots().map((s) => 
      s.docs.map((d) => Pedido.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());
  }

  Future<void> actualizarEstado(String id, String nuevoEstado) {
    return _db.doc(id).update({'estado': nuevoEstado});
  }

  Future<void> eliminar(String id) async {
    final detalles = await _detalleDb.where('id_pedido', isEqualTo: id).get();
    for (var d in detalles.docs) await d.reference.delete();
    await _db.doc(id).delete();
  }

  Stream<List<DetallePedido>> streamDetalles(String idPedido) {
    return _detalleDb.where('id_pedido', isEqualTo: idPedido).snapshots().map((s) => 
      s.docs.map((d) => DetallePedido.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());
  }
}