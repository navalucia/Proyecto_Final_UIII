import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';

class ProductDetailScreen extends StatelessWidget {
  final Producto producto;
  const ProductDetailScreen({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: Text(producto.nombre)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WebImage(url: producto.urlImagen, width: double.infinity, height: 250),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(producto.nombre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.cafeOscuro)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Text('\$${producto.precio.toStringAsFixed(2)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                    const Spacer(),
                    if (producto.stock < 10) Chip(label: Text('Solo ${producto.stock} restantes', style: const TextStyle(fontSize: 12)), backgroundColor: Colors.orange.shade100),
                  ]),
                  const SizedBox(height: 16),
                  const Text('Descripción', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(producto.descripcion, style: TextStyle(color: Colors.grey[700], height: 1.5)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Agregar al carrito
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('✅ Agregado al carrito'), backgroundColor: AppTheme.cafeMedio),
                        );
                      },
                      icon: const Icon(Icons.shopping_cart),
                      label: const Text('Agregar al Carrito'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}