import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/metodopago.dart';

class MetodoPagoService {
  final _db = FirebaseFirestore.instance.collection('metodospago');

  Stream<List<MetodoPago>> stream() => _db.snapshots().map(
    (s) => s.docs.map((d) => MetodoPago.fromMap(d.id, d.data() as Map<String, dynamic>)).toList()
  );

  Future<String> crear(MetodoPago m) async {
    final ref = await _db.add(m.toMap());
    return ref.id;
  }

  Future<void> actualizar(String id, Map<String, dynamic> data) => _db.doc(id).update(data);
  Future<void> eliminar(String id) => _db.doc(id).delete();
}