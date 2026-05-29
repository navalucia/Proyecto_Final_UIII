import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';
import 'login_screen.dart';
import 'home_menu_screen.dart';
import 'admin_dashboard_screen.dart';

// ============================================================================
// WIDGET PRINCIPAL
// ============================================================================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

// ============================================================================
// ESTADO DEL WIDGET
// ============================================================================
class _RegisterScreenState extends State<RegisterScreen> {
  
  // 🔹 Controllers del formulario
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _urlFotoCtrl = TextEditingController();

  // 🔹 Estado de la UI
  bool _loading = false;
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  // 🔹 Limpiar recursos
  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _telefonoCtrl.dispose();
    _urlFotoCtrl.dispose();
    super.dispose();
  } // ← ✅ CIERRE DE dispose()

  // ============================================================================
  // MÉTODO DE REGISTRO
  // ============================================================================
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_passCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Contraseñas no coinciden'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // 1. Crear en Firebase Auth
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );

      // 2. Verificar si es admin
      final email = _emailCtrl.text.trim().toLowerCase();
      final isAdmin = email == 'cafe123456@gmail.com';

      // 3. Guardar en Firestore
      await FirebaseFirestore.instance.collection('usuarios').doc(cred.user!.uid).set({
        'nombre': _nombreCtrl.text.trim(),
        'email': email,
        'telefono': _telefonoCtrl.text.trim(),
        'url_foto': _urlFotoCtrl.text.trim().isEmpty ? null : _urlFotoCtrl.text.trim(),
        'rol': isAdmin ? 'admin' : 'cliente',
        'fecha_registro': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      // 4. Mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Registro exitoso'), backgroundColor: AppTheme.cafeMedio),
      );

      // 5. Redirección
      if (isAdmin) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
          (route) => false,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeMenuScreen()),
          (route) => false,
        );
      }
      
    } on FirebaseAuthException catch (e) {
      String msg = '❌ ${e.code}';
      if (e.code == 'weak-password') msg = '❌ Contraseña muy débil';
      if (e.code == 'email-already-in-use') msg = '❌ Email ya registrado';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  } // ← ✅ CIERRE DE _register()

  // ============================================================================
  // CONSTRUCTOR DE UI
  // ============================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(
        title: const Text('Crear Cuenta'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 👤 Foto de perfil
                    Center(
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: AppTheme.cafeCrema,
                        child: WebImage(url: _urlFotoCtrl.text, width: 80, height: 80, placeholderIcon: Icons.person),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 📝 Campos del formulario
                    _field('URL Foto', Icons.image, _urlFotoCtrl, TextInputType.url),
                    _spacer(),
                    _field('Nombre *', Icons.person, _nombreCtrl),
                    _spacer(),
                    _field('Email *', Icons.email, _emailCtrl, TextInputType.emailAddress),
                    _spacer(),
                    _field('Teléfono *', Icons.phone, _telefonoCtrl, TextInputType.phone),
                    _spacer(),
                    _fieldPass('Contraseña *', Icons.lock, _passCtrl, _obscurePass, (v) => setState(() => _obscurePass = v)),
                    _spacer(),
                    _fieldPass('Confirmar *', Icons.lock_outline, _confirmCtrl, _obscureConfirm, (v) => setState(() => _obscureConfirm = v)),
                    _spacer(),

                    // ✅ Botón Registrarse
                    ElevatedButton.icon(
                      onPressed: _loading ? null : _register,
                      icon: const Icon(Icons.person_add),
                      label: const Text('Registrarse'),
                    ),
                    _spacer(),

                    // 🔗 Ir a Login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('¿Ya tienes cuenta? '),
                        TextButton(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          ),
                          child: const Text('Iniciar sesión', style: TextStyle(color: AppTheme.cafeMedio, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ], // ← ✅ CIERRE DE children[]
                ), // ← ✅ CIERRE DE Column
              ), // ← ✅ CIERRE DE Form
            ), // ← ✅ CIERRE DE SingleChildScrollView/Center
    ); // ← ✅ CIERRE DE Scaffold
  } // ← ✅ CIERRE DE build()

  // ============================================================================
  // HELPERS DE UI
  // ============================================================================
  
  Widget _spacer() => const SizedBox(height: 12);

  Widget _field(String label, IconData icon, TextEditingController ctrl, [TextInputType? type]) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.cafeMedio),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.white,
      ),
      keyboardType: type,
      validator: (v) => v!.trim().isEmpty ? 'Requerido' : null,
    );
  }

  Widget _fieldPass(String label, IconData icon, TextEditingController ctrl, bool obscure, ValueChanged<bool> onToggle) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.cafeMedio),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility : Icons.visibility_off, color: AppTheme.cafeMedio),
          onPressed: () => onToggle(!obscure),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.white,
      ),
      obscureText: obscure,
      validator: (v) => v!.length < 6 ? 'Mínimo 6 caracteres' : null,
    );
  }
} // ← ✅ CIERRE DE _RegisterScreenState
// ============================================================================
// FIN DEL ARCHIVO
// ============================================================================