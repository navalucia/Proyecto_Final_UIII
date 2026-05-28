import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String ADMIN_EMAIL = 'cafe123456@gmail.com';
  static const String ADMIN_PASS = 'cafe789';

  Stream<User?> get authChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  bool isAdmin(String? email) => email?.toLowerCase() == ADMIN_EMAIL.toLowerCase();

  Future<Usuario?> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    return await getUsuarioData();
  }

  Future<Usuario?> register(String email, String password, String nombre, String telefono, {String? urlFoto}) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final usuario = Usuario(
      id: cred.user!.uid,
      nombre: nombre,
      email: email,
      telefono: telefono,
      urlFoto: urlFoto,
      rol: isAdmin(email) ? 'admin' : 'cliente',
      fechaRegistro: DateTime.now(),
    );
    await _firestore.collection('usuarios').doc(usuario.id).set(usuario.toMap());
    return usuario;
  }

  Future<void> logout() => _auth.signOut();

  Future<Usuario?> getUsuarioData() async {
    final user = currentUser;
    if (user == null) return null;
    final doc = await _firestore.collection('usuarios').doc(user.uid).get();
    return doc.exists ? Usuario.fromMap(doc.id, doc.data()!) : null;
  }

  Future<void> updatePerfil({String? nombre, String? telefono, String? urlFoto}) async {
    final user = currentUser;
    if (user == null) return;
    final updates = <String, dynamic>{};
    if (nombre != null) updates['nombre'] = nombre;
    if (telefono != null) updates['telefono'] = telefono;
    if (urlFoto != null) updates['url_foto'] = urlFoto;
    if (updates.isNotEmpty) {
      await _firestore.collection('usuarios').doc(user.uid).update(updates);
    }
  }
}