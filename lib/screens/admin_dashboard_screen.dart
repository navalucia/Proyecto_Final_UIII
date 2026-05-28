import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/usuario.dart';
import '../theme/app_theme.dart';
import 'crud_categorias_screen.dart';
import 'crud_productos_screen.dart';
import 'crud_metodospago_screen.dart';
import 'admin_pedidos_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/login'));
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio)));
    }

    return FutureBuilder<Usuario?>(
      future: auth.getUsuarioData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio)));
        }

        final usuario = snapshot.data;
        final esAdmin = (usuario != null && usuario.rol == 'admin') || auth.isAdmin(user.email);

        if (!esAdmin) {
          Future.microtask(() => Navigator.pushReplacementNamed(context, '/login'));
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio)));
        }

        return Scaffold(
          backgroundColor: AppTheme.cafeFondo,
          appBar: AppBar(
            title: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.admin_panel_settings), SizedBox(width: 8), Text('Panel Admin')]),
            actions: [
              IconButton(icon: const Icon(Icons.logout), onPressed: () async {
                await auth.logout();
                if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
              }),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.3,
              children: [
                _adminCard(context, Icons.label, 'Categorías', 'Organizar menú', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrudCategoriasScreen()))),
                _adminCard(context, Icons.inventory_2, 'Productos', 'CRUD completo', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrudProductosScreen()))),
                _adminCard(context, Icons.payment, 'Métodos Pago', 'Activar/Desactivar', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrudMetodosPagoScreen()))),
                _adminCard(context, Icons.receipt_long, 'Pedidos', 'Ver y actualizar estado', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPedidosScreen()))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _adminCard(BuildContext c, IconData icon, String title, String sub, VoidCallback onTap) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: AppTheme.cafeMedio),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.cafeOscuro)),
              const SizedBox(height: 4),
              Text(sub, style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}