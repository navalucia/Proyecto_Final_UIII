import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TestPermissionsScreen extends StatelessWidget {
  const TestPermissionsScreen({super.key});

  Future<void> _testFirestore(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ No hay usuario autenticado')));
        return;
      }

      // Intentar escribir
      await FirebaseFirestore.instance.collection('test').doc('permisos').set({
        'timestamp': DateTime.now().toIso8601String(),
        'userId': user.uid,
      });

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Firestore: PERMISOS OK'), backgroundColor: Colors.green));

      // Limpiar
      await FirebaseFirestore.instance.collection('test').doc('permisos').delete();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Firestore: ${e.toString()}'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🧪 Test Permisos')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () => _testFirestore(context),
              icon: const Icon(Icons.cloud_upload),
              label: const Text('Probar Firestore Write'),
            ),
            const SizedBox(height: 16),
            Text('Usuario: ${FirebaseAuth.instance.currentUser?.email ?? "No logueado"}'),
          ],
        ),
      ),
    );
  }
}