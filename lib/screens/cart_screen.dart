import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';
// TODO: Importar tu modelo de carrito y servicio

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // TODO: Cargar items del carrito desde servicio/provider
  final List<Map<String, dynamic>> _items = []; // Placeholder
  double get _total => _items.fold(0, (sum, item) => sum + (item['precio'] * item['cantidad']));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('🛒 Carrito')),
      body: _items.isEmpty
          ? const Center(child: Text('Tu carrito está vacío ☕', style: TextStyle(fontSize: 16, color: AppTheme.cafeOscuro)))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (_, i) {
                      final item = _items[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          leading: WebImage(url: item['url_imagen'], width: 60, height: 60),
                          title: Text(item['nombre']),
                          subtitle: Text('\$${item['precio']} x ${item['cantidad']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => _updateQty(i, -1)),
                              Text('${item['cantidad']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => _updateQty(i, 1)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('\$${_total.toStringAsFixed(2)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                      ]),
                      const SizedBox(height: 12),
                      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _checkout, child: const Text('Proceder al Pago'))),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _updateQty(int index, int delta) {
    setState(() {
      _items[index]['cantidad'] = (_items[index]['cantidad'] + delta).clamp(1, 99);
    });
  }

  void _checkout() {
    // TODO: Navegar a pantalla de checkout con selección de método de pago y dirección
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🚧 Checkout en desarrollo'), backgroundColor: AppTheme.cafeMedio),
    );
  }
}