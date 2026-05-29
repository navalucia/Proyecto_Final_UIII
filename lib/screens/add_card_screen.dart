import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});
  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();   // "Visa", "MasterCard"
  final _numeroCtrl = TextEditingController();   // "1234567812345678"
  final _vencCtrl = TextEditingController();     // "MM/AA"
  final _titularCtrl = TextEditingController();  // Nombre del titular
  
  bool _loading = false;
  bool _obscureCvv = true;
  String _cvv = '';

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _numeroCtrl.dispose();
    _vencCtrl.dispose();
    _titularCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardarTarjeta() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      // 🔐 En producción: usar Stripe/PayPal para tokenizar
      // Aquí simulamos guardando solo últimos 4 dígitos
      final ultimos4 = _numeroCtrl.text.trim().substring(_numeroCtrl.text.length - 4);
      
      // Guardar en colección 'metodos_pago_usuario'
      await FirebaseFirestore.instance.collection('metodos_pago_usuario').add({
        'id_usuario': user.uid,
        'tipo': 'tarjeta',
        'nombre_tarjeta': _nombreCtrl.text.trim(),
        'ultimos_4_digitos': ultimos4,
        'titular': _titularCtrl.text.trim(),
        'vencimiento': _vencCtrl.text.trim(),
        'es_predeterminado': false,
        'fecha_registro': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Tarjeta agregada'), backgroundColor: AppTheme.cafeMedio),
        );
        Navigator.pop(context, true); // Indicar que se agregó exitosamente
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo ?? Colors.grey[100],
      appBar: AppBar(
        title: const Text('💳 Agregar Tarjeta'),
        backgroundColor: AppTheme.cafeOscuro,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 🎨 Preview visual de la tarjeta
                    _cardPreview(),
                    const SizedBox(height: 24),

                    // 📝 Campos del formulario
                    _textField('Nombre en la tarjeta', Icons.person, _titularCtrl, validator: (v) => v!.isEmpty ? 'Requerido' : null),
                    const SizedBox(height: 12),
                    
                    _textField('Tipo de tarjeta', Icons.credit_card, _nombreCtrl, 
                        hint: 'Ej: Visa, MasterCard',
                        validator: (v) => v!.isEmpty ? 'Requerido' : null),
                    const SizedBox(height: 12),
                    
                    _textField('Número de tarjeta', Icons.credit_card, _numeroCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 19,
                        hint: '1234 5678 1234 5678',
                        validator: (v) {
                          final nums = v!.replaceAll(' ', '');
                          if (nums.length < 16) return '16 dígitos requeridos';
                          return null;
                        },
                        onChanged: (val) {
                          // Formato automático: XXXX XXXX XXXX XXXX
                          final clean = val.replaceAll(' ', '');
                          final formatted = clean.replaceAllMapped(RegExp(r'.{1,4}'), (m) => '${m.group(0)} ').trim();
                          if (formatted != _numeroCtrl.text) {
                            _numeroCtrl.value = TextEditingValue(
                              text: formatted,
                              selection: TextSelection.collapsed(offset: formatted.length),
                            );
                          }
                        }),
                    const SizedBox(height: 12),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _textField('Vencimiento', Icons.calendar_today, _vencCtrl,
                              keyboardType: TextInputType.datetime,
                              maxLength: 5,
                              hint: 'MM/AA',
                              validator: (v) {
                                if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(v!)) return 'Formato MM/AA';
                                return null;
                              },
                              onChanged: (val) {
                                // Formato automático: MM/AA
                                final clean = val.replaceAll('/', '');
                                if (clean.length >= 2) {
                                  _vencCtrl.value = TextEditingValue(
                                    text: '${clean.substring(0, 2)}/${clean.substring(2, 4)}',
                                    selection: TextSelection.collapsed(offset: 5),
                                  );
                                }
                              }),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: TextEditingController(text: _cvv),
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            obscureText: _obscureCvv,
                            decoration: InputDecoration(
                              labelText: 'CVV',
                              prefixIcon: const Icon(Icons.lock, color: AppTheme.cafeMedio),
                              suffixIcon: IconButton(
                                icon: Icon(_obscureCvv ? Icons.visibility : Icons.visibility_off, color: AppTheme.cafeMedio),
                                onPressed: () => setState(() => _obscureCvv = !_obscureCvv),
                              ),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              filled: true,
                              fillColor: Colors.white,
                              counterText: '',
                            ),
                            validator: (v) => v!.length < 3 ? 'CVV inválido' : null,
                            onChanged: (v) => _cvv = v,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // ✅ Botón Guardar
                    ElevatedButton.icon(
                      onPressed: _guardarTarjeta,
                      icon: _loading 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.save),
                      label: Text(_loading ? 'Guardando...' : 'Guardar Tarjeta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.cafeMedio,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // 🔗 Cancelar
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar', style: TextStyle(color: AppTheme.cafeMedio)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // 🎨 Widget: Preview visual de tarjeta
  Widget _cardPreview() {
    final numero = _numeroCtrl.text.isEmpty ? '•••• •••• •••• ••••' : _numeroCtrl.text;
    final titular = _titularCtrl.text.isEmpty ? 'TU NOMBRE' : _titularCtrl.text.toUpperCase();
    final venc = _vencCtrl.text.isEmpty ? 'MM/AA' : _vencCtrl.text;
    final tipo = _nombreCtrl.text.isEmpty ? 'TARJETA' : _nombreCtrl.text.toUpperCase();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppTheme.cafeMedio, AppTheme.cafeOscuro]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(tipo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              const Icon(Icons.credit_card, color: Colors.white70, size: 32),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            numero.length > 19 ? '${numero.substring(0, 19)}...' : numero,
            style: const TextStyle(color: Colors.white, fontSize: 20, letterSpacing: 2, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TITULAR', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  Text(titular, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('VENCE', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  Text(venc, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 📝 Widget helper para campos de texto
  Widget _textField(String label, IconData icon, TextEditingController ctrl, {
    TextInputType? keyboardType,
    int? maxLength,
    String? hint,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.cafeMedio),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.white,
        counterText: maxLength != null ? '' : null,
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }
}