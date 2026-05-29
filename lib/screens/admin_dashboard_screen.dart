import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'crud_categorias_screen.dart';
import 'crud_productos_screen.dart';
import 'crud_metodospago_screen.dart';
import 'admin_pedidos_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    
    // 🔒 Validación segura de admin
    if (user == null || user.email?.toLowerCase().trim() != 'cafe123456@gmail.com') {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/login'));
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio)));
    }

    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(
        title: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.admin_panel_settings),
          SizedBox(width: 8),
          Text('Panel Admin'),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await AuthService().logout();
              if (mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      // ✅ SingleChildScrollView + GridView con shrinkWrap evita pantalla blanca
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🎨 Header con gradiente
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.cafeMedio, AppTheme.cafeOscuro]),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: AppTheme.cafeOscuro.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: const Column(
                children: [
                  Icon(Icons.local_cafe, color: Colors.white, size: 40),
                  SizedBox(height: 8),
                  Text('Bienvenido, Administrador', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Gestiona productos, pedidos y pagos', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            const Text('Accesos Rápidos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.cafeOscuro)),
            const SizedBox(height: 12),
            
            //  Grid de opciones (shrinkWrap: true es CLAVE para evitar pantalla blanca)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                _adminCard('📂 Categorías', 'Gestionar menú', Icons.category, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrudCategoriasScreen()))),
                _adminCard('☕ Productos', 'CRUD completo', Icons.inventory_2, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrudProductosScreen()))),
                _adminCard('💳 Métodos de Pago', 'Configurar pagos', Icons.payment, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrudMetodosPagoScreen()))),
                _adminCard(' Pedidos', 'Ver y actualizar', Icons.receipt_long, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPedidosScreen()))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _adminCard(String title, String sub, IconData icon, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: AppTheme.cafeMedio),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.cafeOscuro)),
              const SizedBox(height: 4),
              Text(sub, style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}