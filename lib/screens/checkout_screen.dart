import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/carrito_service.dart';
import '../theme/app_theme.dart';
import 'home_menu_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final double total;
  const CheckoutScreen({super.key, required this.total});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _carritoService = CarritoService();
  final _direccionCtrl = TextEditingController();
  
  String? _metodoPagoId;
  String? _metodoPagoNombre;
  bool _loading = false;

  @override
  void dispose() {
    _direccionCtrl.dispose();
    super.dispose();
  }

  Future<void> _procesarPago() async {
    if (_metodoPagoId == null) {
      _showMessage('Selecciona un método de pago', Colors.orange);
      return;
    }
    if (_direccionCtrl.text.trim().isEmpty) {
      _showMessage('Ingresa una dirección de entrega', Colors.orange);
      return;
    }

    setState(() => _loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      debugPrint(' Iniciando proceso de pago para usuario: ${user.uid}');

      // 1. Obtener items del carrito
      final items = await _carritoService.stream().first;
      debugPrint('📦 Items en carrito: ${items.length}');
      
      if (items.isEmpty) throw Exception('El carrito está vacío');

      // 2. Crear pedido
      debugPrint('📝 Creando documento de pedido...');
      final pedidoRef = await FirebaseFirestore.instance.collection('pedidos').add({
        'id_usuario': user.uid,
        'id_metodo_pago': _metodoPagoId,
        'nombre_metodo_pago': _metodoPagoNombre,
        'total': widget.total,
        'estado': 'pendiente',
        'direccion_entrega': _direccionCtrl.text.trim(),
        'fecha': FieldValue.serverTimestamp(),
      });
      
      debugPrint('✅ Pedido creado con ID: ${pedidoRef.id}');

      // 3. Crear detalles del pedido
      debugPrint('📋 Creando detalles del pedido...');
      final batch = FirebaseFirestore.instance.batch();
      int detallesCreados = 0;
      
      for (final item in items) {
        final ref = FirebaseFirestore.instance.collection('detallepedido').doc();
        batch.set(ref, {
          'id_pedido': pedidoRef.id,
          'id_producto': item['id_producto'],
          'cantidad': item['cantidad'],
          'precio_unitario': item['precio'],
          'subtotal': (item['precio'] as num) * (item['cantidad'] as num),
        });
        detallesCreados++;
      }
      
      await batch.commit();
      debugPrint('✅ $detallesCreados detalles creados correctamente');

      // 4. Limpiar carrito
      await _carritoService.limpiar();
      debugPrint('🗑️ Carrito limpiado');

      // 5. REDIRECCIÓN GARANTIZADA
      if (!mounted) {
        debugPrint('⚠️ Widget no montado, esperando...');
        await Future.delayed(const Duration(milliseconds: 500));
      }

      if (mounted) {
        debugPrint('🔄 Redirigiendo al home...');
        
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('✅ ¡Pedido creado exitosamente!', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            backgroundColor: AppTheme.cafeMedio ?? Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Esperar un momento para que el usuario vea el mensaje
        await Future.delayed(const Duration(milliseconds: 1500));

        // Redirigir al Home y limpiar toda la navegación
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeMenuScreen()),
            (route) => false, // Elimina todas las rutas anteriores
          );
          debugPrint('✅ Redirección completada al HomeMenuScreen');
        }
      } else {
        debugPrint('❌ No se pudo redirigir: widget no montado');
      }

    } catch (e, stackTrace) {
      debugPrint('❌ ERROR en procesamiento de pago: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (mounted) {
        _showMessage('Error al procesar el pedido: $e', Colors.red);
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String msg, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo ?? Colors.grey[100],
      appBar: AppBar(
        title: const Text('🧾 Finalizar Compra'),
        backgroundColor: AppTheme.cafeOscuro,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppTheme.cafeMedio),
                  SizedBox(height: 16),
                  Text('Procesando tu pedido...', style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 💰 Total
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total a pagar:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                            '\$${widget.total.toStringAsFixed(2)}',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.cafeMedio),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // 📍 Dirección
                  const Text('Dirección de entrega', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _direccionCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Ingresa tu dirección completa',
                      prefixIcon: const Icon(Icons.location_on, color: AppTheme.cafeMedio),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // 💳 Métodos de Pago
                  const Text('Método de Pago', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),

                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('metodospago').where('estado', isEqualTo: 'activo').snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red));
                      if (!snapshot.hasData) return const CircularProgressIndicator();
                      
                      final metodos = snapshot.data!.docs;
                      if (metodos.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orange.shade200)),
                          child: const Row(children: [
                            Icon(Icons.info_outline, color: Colors.orange),
                            SizedBox(width: 8),
                            Expanded(child: Text('No hay métodos de pago disponibles. Contacta al administrador.', style: TextStyle(color: Colors.orange))),
                          ]),
                        );
                      }

                      return Column(
                        children: metodos.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final nombre = data['nombre'] ?? 'Método';
                          final id = doc.id;
                          
                          IconData icon = Icons.payment;
                          if (nombre.toLowerCase().contains('efectivo')) icon = Icons.money;
                          else if (nombre.toLowerCase().contains('tarjeta')) icon = Icons.credit_card;

                          return RadioListTile<String>(
                            title: Row(children: [Icon(icon, color: AppTheme.cafeMedio), const SizedBox(width: 8), Text(nombre)]),
                            value: id,
                            groupValue: _metodoPagoId,
                            activeColor: AppTheme.cafeMedio,
                            onChanged: (val) {
                              setState(() {
                                _metodoPagoId = val;
                                _metodoPagoNombre = nombre;
                              });
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                  
                  // 🎯 Botón Confirmar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _metodoPagoId == null ? null : _procesarPago,
                      icon: _loading 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.check_circle, size: 24),
                      label: Text(
                        _loading ? 'Procesando...' : 'Confirmar Pedido',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.cafeMedio,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}