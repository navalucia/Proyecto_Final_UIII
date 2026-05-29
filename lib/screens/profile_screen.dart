import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';
import 'login_screen.dart';
import 'user_orders_screen.dart'; // ✅ Import para la pantalla de pedidos

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService();
  final _nombreCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _urlFotoCtrl = TextEditingController();
  
  bool _editing = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _telefonoCtrl.dispose();
    _urlFotoCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final user = await _auth.getUsuarioData();
      if (mounted && user != null) {
        setState(() {
          _nombreCtrl.text = user.nombre;
          _telefonoCtrl.text = user.telefono;
          _urlFotoCtrl.text = user.urlFoto ?? '';
        });
      }
    } catch (e) {
      debugPrint('❌ Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!mounted) return;
    if (_nombreCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Nombre requerido'), backgroundColor: Colors.red),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await _auth.updatePerfil(
        nombre: _nombreCtrl.text.trim(),
        telefono: _telefonoCtrl.text.trim(),
        urlFoto: _urlFotoCtrl.text.trim().isEmpty ? null : _urlFotoCtrl.text.trim(),
      );
      if (mounted) {
        setState(() => _editing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Actualizado'), backgroundColor: AppTheme.cafeMedio),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ✅ FUNCIÓN CORREGIDA: Navega a la pantalla REAL de pedidos
  void _irAMisPedidos() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UserOrdersScreen()),
    );
  }

  void _confirmarLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await _auth.logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Salir', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(
        title: const Text('👤 Mi Perfil'),
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.check : Icons.edit),
            onPressed: () {
              if (_editing) {
                _save();
              } else {
                setState(() => _editing = true);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadData(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.cafeCrema,
                    child: WebImage(
                      url: _urlFotoCtrl.text,
                      width: 100,
                      height: 100,
                      placeholderIcon: Icons.person,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.cafeCrema,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.email, size: 16),
                        const SizedBox(width: 6),
                        Text(_auth.currentUser?.email ?? '', 
                            style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_editing) ...[
                    _profileField('URL Foto', Icons.image, _urlFotoCtrl, keyboardType: TextInputType.url, enabled: true),
                    const SizedBox(height: 12),
                  ],
                  _profileField('Nombre', Icons.person, _nombreCtrl, enabled: _editing),
                  const SizedBox(height: 12),
                  _profileField('Teléfono', Icons.phone, _telefonoCtrl, keyboardType: TextInputType.phone, enabled: _editing),
                  const SizedBox(height: 32),
                  
                  // 📦 Botón: Ver Mis Pedidos
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _irAMisPedidos, // ✅ Ahora llama a la función corregida
                      icon: const Icon(Icons.receipt_long, color: AppTheme.cafeMedio),
                      label: const Text('Ver Mis Pedidos', style: TextStyle(color: AppTheme.cafeMedio, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppTheme.cafeMedio),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // 🚪 Cerrar Sesión
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _confirmarLogout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Cerrar Sesión'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _profileField(String label, IconData icon, TextEditingController ctrl,
      {bool enabled = false, TextInputType? keyboardType}) {
    return TextField(
      controller: ctrl,
      enabled: enabled,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: enabled ? AppTheme.cafeMedio : Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: enabled ? Colors.white : AppTheme.cafeCrema,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: TextStyle(color: enabled ? Colors.black87 : Colors.grey[600]),
    );
  }
}