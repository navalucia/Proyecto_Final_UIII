import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Cargar favoritos desde servicio
    final favoritos = <Map<String, dynamic>>[]; // Placeholder

    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('❤️ Favoritos')),
      body: favoritos.isEmpty
          ? const Center(child: Text('No tienes favoritos aún', style: TextStyle(color: AppTheme.cafeOscuro)))
          : ListView.builder(
              itemCount: favoritos.length,
              itemBuilder: (_, i) {
                final f = favoritos[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: WebImage(url: f['url_imagen'], width: 60, height: 60),
                    title: Text(f['nombre']),
                    subtitle: Text('\$${f['precio']}'),
                    trailing: IconButton(icon: const Icon(Icons.favorite, color: Colors.red), onPressed: () {}),
                    onTap: () {
                      // TODO: Navegar a detalle
                    },
                  ),
                );
              },
            ),
    );
  }
}