import 'package:flutter/material.dart';
import '../services/favoritos_service.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final _service = FavoritosService();

    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('❤️ Mis Favoritos')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.stream(),
        builder: (_, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio));
          final favs = s.data!;
          if (favs.isEmpty) return const Center(child: Text('No tienes favoritos aún', style: TextStyle(color: AppTheme.cafeOscuro)));
          
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemCount: favs.length,
            itemBuilder: (_, i) {
              final f = favs[i];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), child: WebImage(url: f['url_imagen'], width: double.infinity, height: 120))),
                    Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(f['nombre'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text('\$${(f['precio'] as num).toStringAsFixed(2)}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                      const SizedBox(height: 8),
                      SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () => _service.toggle(f['id_producto'], '', 0, ''), icon: const Icon(Icons.delete, size: 16), label: const Text('Quitar', style: TextStyle(fontSize: 12))))
                    ]))
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}