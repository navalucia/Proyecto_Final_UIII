import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/client.dart';

class ClientService {
  final _db = FirebaseFirestore.instance.collection('clientes');

  Stream<List<Client>> getClients() {
    return _db.snapshots().map((s) =>
      s.docs.map((d) => Client.fromMap(d.id, d.data())).toList()
    );
  }

  Future<void> addClient(Client client) {
    return _db.add(client.toMap());
  }

  Future<void> deleteClient(String id) {
    return _db.doc(id).delete();
  }
}
