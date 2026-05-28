import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'register_screen.dart';
import 'home_menu_screen.dart'; // ← Asegúrate que este archivo existe
import 'admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _auth = AuthService();
  bool _loading = false, _obscure = true;

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      await _auth.login(_email.text.trim(), _pass.text);
      final usuario = await _auth.getUsuarioData();
      if (!mounted) return;
      final emailTyped = _email.text.trim();
      final esAdmin = (usuario != null && usuario.rol == 'admin') || _auth.isAdmin(emailTyped);
      if (esAdmin) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeMenuScreen()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  } // ← LLAVE DE CIERRE DE _login()

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_cafe, size: 80, color: AppTheme.cafeMedio),
              const SizedBox(height: 32),
              TextField(controller: _email, decoration: InputDecoration(labelText: 'Correo', prefixIcon: const Icon(Icons.email), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              TextField(controller: _pass, decoration: InputDecoration(labelText: 'Contraseña', prefixIcon: const Icon(Icons.lock), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _obscure = !_obscure))), obscureText: _obscure),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _loading ? null : _login, child: _loading ? const SizedBox(width:20,height:20,child:CircularProgressIndicator(color:Colors.white)) : const Text('Iniciar Sesión'))),
              const SizedBox(height: 16),
              TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())), child: const Text('¿No tienes cuenta? Regístrate', style: TextStyle(color: AppTheme.cafeMedio))),
            ],
          ),
        ),
      ),
    );
  } // ← LLAVE DE CIERRE DE build()
} // ← LLAVE DE CIERRE DE _LoginScreenState