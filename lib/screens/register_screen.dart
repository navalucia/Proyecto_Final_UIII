import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _telefono = TextEditingController();
  final _urlFoto = TextEditingController();
  final _auth = AuthService();
  bool _loading = false, _obscurePass = true, _obscureConfirm = true;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pass.text != _confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Las contraseñas no coinciden'), backgroundColor: Colors.red));
      return;
    }
    setState(() => _loading = true);
    try {
      await _auth.register(_email.text.trim(), _pass.text, _nombre.text.trim(), _telefono.text.trim(), urlFoto: _urlFoto.text.trim().isEmpty ? null : _urlFoto.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Registro exitoso'), backgroundColor: AppTheme.cafeMedio));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ ${e.toString().replaceAll('FirebaseAuth:', '').trim()}'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('Crear Cuenta')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: Column(children: [
                      CircleAvatar(radius: 40, backgroundColor: AppTheme.cafeCrema, child: WebImage(url: _urlFoto.text, width: 80, height: 80, placeholderIcon: Icons.person)),
                      const SizedBox(height: 8),
                      Text('URL de foto (opcional)', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    ])),
                    const SizedBox(height: 16),
                    TextFormField(controller: _urlFoto, decoration: InputDecoration(labelText: 'URL Imagen', prefixIcon: const Icon(Icons.image), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), keyboardType: TextInputType.url),
                    const SizedBox(height: 12),
                    TextFormField(controller: _nombre, decoration: InputDecoration(labelText: 'Nombre', prefixIcon: const Icon(Icons.person), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), validator: (v) => v!.isEmpty ? 'Requerido' : null),
                    const SizedBox(height: 12),
                    TextFormField(controller: _email, decoration: InputDecoration(labelText: 'Correo', prefixIcon: const Icon(Icons.email), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), keyboardType: TextInputType.emailAddress, validator: (v) => v!.isEmpty || !v.contains('@') ? 'Correo inválido' : null),
                    const SizedBox(height: 12),
                    TextFormField(controller: _telefono, decoration: InputDecoration(labelText: 'Teléfono', prefixIcon: const Icon(Icons.phone), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), keyboardType: TextInputType.phone, validator: (v) => v!.isEmpty ? 'Requerido' : null),
                    const SizedBox(height: 12),
                    TextFormField(controller: _pass, decoration: InputDecoration(labelText: 'Contraseña', prefixIcon: const Icon(Icons.lock), suffixIcon: IconButton(icon: Icon(_obscurePass ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _obscurePass = !_obscurePass))), obscureText: _obscurePass, validator: (v) => v!.length < 6 ? 'Mínimo 6 caracteres' : null),
                    const SizedBox(height: 12),
                    TextFormField(controller: _confirm, decoration: InputDecoration(labelText: 'Confirmar', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(icon: Icon(_obscureConfirm ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm))), obscureText: _obscureConfirm, validator: (v) => v!.isEmpty ? 'Requerido' : null),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(onPressed: _register, icon: const Icon(Icons.person_add), label: const Text('Registrarse')),
                    const SizedBox(height: 16),
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('¿Ya tienes cuenta? Inicia sesión', style: TextStyle(color: AppTheme.cafeMedio))),
                  ],
                ),
              ),
            ),
    );
  }
}