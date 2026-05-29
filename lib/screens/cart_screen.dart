import 'package:flutter/material.dart';
import '../services/carrito_service.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final _service = CarritoService();

    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('🛒 Mi Carrito')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.stream(),
        builder: (_, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio));
          final items = s.data!;
          if (items.isEmpty) return _emptyCart(context);
          
          double total = items.fold(0.0, (sum, i) => sum + ((i['precio'] as num) * (i['cantidad'] as num)));

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final item = items[i];
                    return AnimatedContainer(
                      duration: AppTheme.animDuration,
                      curve: AppTheme.animCurve,
                      decoration: AppTheme.cardDecoration(),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: WebImage(url: item['url_imagen'], width: 60, height: 60)),
                        title: Text(item['nombre'], style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('\$${(item['precio'] as num).toStringAsFixed(2)}'),
                        trailing: SizedBox(
                          width: 100,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _qtyButton(Icons.remove, () => _service.actualizar(item['id'], (item['cantidad'] as num).toInt() - 1)),
                              Container(margin: const EdgeInsets.symmetric(horizontal: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: AppTheme.cafeCrema, borderRadius: BorderRadius.circular(20)), child: Text('${item['cantidad']}', style: const TextStyle(fontWeight: FontWeight.bold))),
                              _qtyButton(Icons.add, () => _service.actualizar(item['id'], (item['cantidad'] as num).toInt() + 1)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // 💰 Footer con total y checkout
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, -4))]),
                child: Column(
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      Text('\$${total.toStringAsFixed(2)}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                    ]),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: total > 0 ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(total: total))) : null,
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Finalizar Compra'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.cafeMedio,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _emptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: AppTheme.cafeCrema, shape: BoxShape.circle),
            child: const Icon(Icons.shopping_bag_outlined, size: 64, color: AppTheme.cafeMedio),
          ),
          const SizedBox(height: 24),
          const Text('Tu carrito está vacío ☕', style: TextStyle(fontSize: 18, color: AppTheme.cafeOscuro)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Explorar productos', style: TextStyle(color: AppTheme.cafeMedio, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(color: AppTheme.cafeCrema, shape: BoxShape.circle),
      child: IconButton(icon: Icon(icon, size: 20, color: AppTheme.cafeMedio), onPressed: onTap, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 32, minHeight: 32)),
    );
  }
}