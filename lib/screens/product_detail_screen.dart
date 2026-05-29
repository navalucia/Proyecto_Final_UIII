import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';
import '../services/carrito_service.dart';
import '../services/favoritos_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productoId;
  const ProductDetailScreen({super.key, required this.productoId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _slideAnim;
  final _carritoService = CarritoService();
  final _favoritosService = FavoritosService();
  
  bool _esFavorito = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: AppTheme.animDuration);
    _slideAnim = Tween<double>(begin: 30, end: 0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    _checkFavorito();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _checkFavorito() async {
    final esFav = await _favoritosService.existe(widget.productoId);
    if (mounted) setState(() { _esFavorito = esFav; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(title: const Text('Detalle')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio))
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('productos').doc(widget.productoId).snapshots(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final data = snapshot.data!.data() as Map<String, dynamic>;
                final nombre = data['nombre'] as String;
                final precio = (data['precio'] as num).toDouble();
                final descripcion = data['descripcion'] as String? ?? '';
                final urlImagen = data['url_imagen'] as String?;
                final categoria = data['categoria'] as String? ?? '';
                final disponible = data['disponible'] as bool? ?? true;

                return SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut)),
                  child: CustomScrollView(
                    slivers: [
                      // 🖼️ Imagen grande con gradiente overlay
                      SliverToBoxAdapter(
                        child: Stack(
                          children: [
                            WebImage(url: urlImagen, width: double.infinity, height: 300),
                            Positioned(
                              bottom: 0, left: 0, right: 0,
                              child: Container(
                                height: 80,
                                decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, AppTheme.cafeFondo], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
                              ),
                            ),
                            Positioned(
                              top: 16, right: 16,
                              child: Container(
                                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
                                child: IconButton(
                                  icon: Icon(_esFavorito ? Icons.favorite : Icons.favorite_border, color: _esFavorito ? Colors.red : null),
                                  onPressed: () async {
                                    await _favoritosService.toggle(widget.productoId, nombre, precio, urlImagen ?? '');
                                    setState(() => _esFavorito = !_esFavorito);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 📝 Información
                      SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(20),
                          decoration: AppTheme.cardDecoration(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(child: Text(nombre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.cafeOscuro))),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: AppTheme.cafeCrema, borderRadius: BorderRadius.circular(20)),
                                    child: Text(categoria, style: TextStyle(fontSize: 12, color: AppTheme.cafeMedio)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('\$${precio.toStringAsFixed(2)}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                              const SizedBox(height: 16),
                              const Text('Descripción', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.cafeOscuro)),
                              const SizedBox(height: 8),
                              Text(descripcion, style: TextStyle(color: Colors.grey.shade700, height: 1.5)),
                            ],
                          ),
                        ),
                      ),
                      // 🛒 Botón de acción fijo abajo
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, -4))]),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: disponible ? () async {
                                  await _carritoService.agregar(widget.productoId, nombre, precio, urlImagen ?? '');
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('✅ $nombre agregado al carrito'), backgroundColor: AppTheme.cafeMedio, behavior: SnackBarBehavior.floating),
                                    );
                                  }
                                } : null,
                                icon: const Icon(Icons.shopping_cart),
                                label: Text(disponible ? 'Agregar al Carrito' : 'Producto Agotado'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: disponible ? AppTheme.cafeMedio : Colors.grey,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}