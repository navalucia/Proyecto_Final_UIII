import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService();
  final _nombreCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _urlFotoCtrl = TextEditingController();
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await _auth.getUsuarioData();
    if (user != null && mounted) {
      setState(() {
        _nombreCtrl.text = user.nombre;
        _telefonoCtrl.text = user.telefono;
        _urlFotoCtrl.text = user.urlFoto ?? '';
      });
    }
  }

  Future<void> _save() async {
    await _auth.updatePerfil(
      nombre: _nombreCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim(),
      urlFoto: _urlFotoCtrl.text.trim().isEmpty ? null : _urlFotoCtrl.text.trim(),
    );
    setState(() => _editing = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Perfil actualizado'), backgroundColor: AppTheme.cafeMedio));
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(
        title: const Text('👤 Mi Perfil'),
        actions: [
          if (!_editing)
            IconButton(icon: const Icon(Icons.edit), onPressed: () => setState(() => _editing = true))
          else
            IconButton(icon: const Icon(Icons.check), onPressed: _save),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.cafeCrema,
              child: WebImage(url: _urlFotoCtrl.text, width: 100, height: 100, placeholderIcon: Icons.person),
            ),
            const SizedBox(height: 16),
            if (_editing)
              TextField(controller: _urlFotoCtrl, decoration: InputDecoration(labelText: 'URL Foto', prefixIcon: const Icon(Icons.image), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), keyboardType: TextInputType.url),
            if (_editing) const SizedBox(height: 12),
            Text(user?.email ?? '', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 24),
            _profileField('Nombre', Icons.person, _nombreCtrl, enabled: _editing),
            const SizedBox(height: 12),
            _profileField('Teléfono', Icons.phone, _telefonoCtrl, enabled: _editing),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () async {
                await _auth.logout();
                if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar Sesión'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileField(String label, IconData icon, TextEditingController ctrl, {bool enabled = false}) {
    return TextField(
      controller: ctrl,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.cafeMedio),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: enabled ? Colors.white : AppTheme.cafeCrema,
      ),
    );
  }
}