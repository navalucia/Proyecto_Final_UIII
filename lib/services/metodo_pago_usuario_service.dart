import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/metodo_pago_usuario.dart';

class MetodoPagoService {
  final _db = FirebaseFirestore.instance;
  String get _userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  // Stream de métodos de pago del usuario
  Stream<List<MetodoPagoUsuario>> stream() {
    if (_userId.isEmpty) return Stream.value([]);
    return _db.collection('metodos_pago_usuario')
        .where('id_usuario', isEqualTo: _userId)
        .snapshots()
        .map((snap) => snap.docs.map((d) => MetodoPagoUsuario.fromMap(d.id, d.data())).toList());
  }

  // Agregar tarjeta
  Future<String> agregarTarjeta(String nombreTarjeta, String ultimos4, String token) async {
    if (_userId.isEmpty) throw Exception('Usuario no autenticado');
    final ref = await _db.collection('metodos_pago_usuario').add({
      'id_usuario': _userId,
      'tipo': 'tarjeta',
      'nombre_tarjeta': nombreTarjeta,
      'ultimos_4_digitos': ultimos4,
      'token_pago': token,
      'es_predeterminado': false,
      'fecha_registro': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  // Establecer como predeterminado
  Future<void> setPredeterminado(String id) async {
    // Primero quitar el predeterminado de todos
    final snap = await _db.collection('metodos_pago_usuario')
        .where('id_usuario', isEqualTo: _userId)
        .get();
    final batch = _db.batch();
    for (var doc in snap.docs) {
      batch.update(doc.reference, {'es_predeterminado': false});
    }
    // Luego establecer el nuevo
    batch.update(_db.collection('metodos_pago_usuario').doc(id), {'es_predeterminado': true});
    await batch.commit();
  }

  // Eliminar método de pago
  Future<void> eliminar(String id) async {
    await _db.collection('metodos_pago_usuario').doc(id).delete();
  }

  // Obtener el predeterminado
  Future<MetodoPagoUsuario?> getPredeterminado() async {
    if (_userId.isEmpty) return null;
    final snap = await _db.collection('metodos_pago_usuario')
        .where('id_usuario', isEqualTo: _userId)
        .where('es_predeterminado', isEqualTo: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return MetodoPagoUsuario.fromMap(snap.docs.first.id, snap.docs.first.data());
  }
}