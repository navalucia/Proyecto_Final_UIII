import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/web_image.dart';
import '../services/carrito_service.dart';
import '../services/favoritos_service.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import 'product_detail_screen.dart';

class HomeMenuScreen extends StatefulWidget {
  const HomeMenuScreen({super.key});
  @override
  State<HomeMenuScreen> createState() => _HomeMenuScreenState();
}

class _HomeMenuScreenState extends State<HomeMenuScreen> with SingleTickerProviderStateMixin {
  final _carritoService = CarritoService();
  final _favoritosService = FavoritosService();
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  
  String? _categoriaSeleccionada;
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: AppTheme.animDuration);
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _animController, curve: AppTheme.animCurve));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cafeFondo,
      appBar: AppBar(
        title: const Text('☕ Menú'),
        elevation: 2,
        actions: [
          IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()))),
          IconButton(icon: const Icon(Icons.favorite_border), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen()))),
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            // 🎨 Header con gradiente
            SliverToBoxAdapter(child: _userHeader()),
            
            // 🔍 Barra de búsqueda
            SliverToBoxAdapter(child: _searchBar()),
            
            // 📂 Categorías
            SliverToBoxAdapter(child: _categoriasSection()),
            
            // 📦 Productos
            SliverFillRemaining(child: _productosGrid()),
          ],
        ),
      ),
    );
  }

  // 🎨 Header del usuario con gradiente café
  Widget _userHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.gradientBox(startColor: AppTheme.cafeMedio, endColor: AppTheme.cafeOscuro),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('¡Bienvenido!', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 4),
                const Text('☕ Descubre nuestros productos', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                  child: const Text('Envío gratis en pedidos +/50', style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ],
            ),
          ),
          const Icon(Icons.local_cafe, color: Colors.white70, size: 48),
        ],
      ),
    );
  }

  // 🔍 Barra de búsqueda estilizada
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: AppTheme.cardDecoration(),
        child: TextField(
          onChanged: (val) => setState(() => _busqueda = val.toLowerCase()),
          decoration: InputDecoration(
            hintText: 'Buscar producto...',
            prefixIcon: const Icon(Icons.search, color: AppTheme.cafeMedio),
            suffixIcon: _busqueda.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _busqueda = '')) : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: true,
            fillColor: Colors.transparent,
          ),
        ),
      ),
    );
  }

  // 📂 Sección de categorías
  Widget _categoriasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Categorías', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.cafeOscuro)),
              TextButton(onPressed: () {}, child: const Text('Ver todas', style: TextStyle(color: AppTheme.cafeMedio))),
            ],
          ),
        ),
        SizedBox(
          height: 50,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('categorias').where('activo', isEqualTo: true).snapshots(),
            builder: (_, snapshot) {
              if (!snapshot.hasData) return const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: CircularProgressIndicator(color: AppTheme.cafeMedio));
              final cats = snapshot.data!.docs;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _categoriaChip(null, 'Todos', _categoriaSeleccionada == null),
                  const SizedBox(width: 8),
                  ...cats.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final nombre = data['nombre'] as String;
                    return Padding(padding: const EdgeInsets.only(right: 8), child: _categoriaChip(nombre, nombre, _categoriaSeleccionada == nombre));
                  }),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _categoriaChip(String? id, String label, bool isSelected) {
    return AnimatedContainer(
      duration: AppTheme.animDuration,
      curve: AppTheme.animCurve,
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.cafeMedio : AppTheme.cafeCrema,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isSelected ? AppTheme.cafeOscuro : Colors.transparent),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => _categoriaSeleccionada = id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppTheme.cafeOscuro, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
          ),
        ),
      ),
    );
  }

  // 📦 Grid de productos
  Widget _productosGrid() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('productos').where('disponible', isEqualTo: true).snapshots(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: AppTheme.cafeMedio));
          var productos = snapshot.data!.docs;
          if (_categoriaSeleccionada != null) {
            productos = productos.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return data['categoria'] == _categoriaSeleccionada;
            }).toList();
          }
          if (_busqueda.isNotEmpty) {
            productos = productos.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return (data['nombre'] as String).toLowerCase().contains(_busqueda);
            }).toList();
          }
          if (productos.isEmpty) {
            return const Center(child: Text('No se encontraron productos', style: TextStyle(color: AppTheme.cafeOscuro)));
          }
          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemCount: productos.length,
            itemBuilder: (_, index) => _productoCard(productos[index]),
          );
        },
      ),
    );
  }

  // 🃏 Card de producto con hover effect
  Widget _productoCard(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final id = doc.id;
    final nombre = data['nombre'] as String? ?? 'Producto';
    final precio = (data['precio'] as num?)?.toDouble() ?? 0.0;
    final urlImagen = data['url_imagen'] as String?;
    final disponible = data['disponible'] as bool? ?? true;

    return AnimatedContainer(
      duration: AppTheme.animDuration,
      curve: AppTheme.animCurve,
      decoration: AppTheme.cardDecoration(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppTheme.cardRadius,
          onTap: disponible ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(productoId: id))) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Imagen con badge de disponible
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: WebImage(url: urlImagen, width: double.infinity, height: 120),
                  ),
                  if (!disponible)
                    Positioned.fill(
                      child: Container(color: Colors.black54, child: const Center(child: Text('Agotado', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
                    ),
                  Positioned(
                    top: 8, right: 8,
                    child: FutureBuilder<bool>(
                      future: _favoritosService.existe(id),
                      builder: (_, snap) {
                        final esFav = snap.data ?? false;
                        return Container(
                          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
                          child: IconButton(
                            icon: Icon(esFav ? Icons.favorite : Icons.favorite_border, color: esFav ? Colors.red : null, size: 20),
                            onPressed: () => _favoritosService.toggle(id, nombre, precio, urlImagen ?? ''),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              // Info del producto
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('\$${precio.toStringAsFixed(2)}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.cafeMedio)),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: disponible ? () => _agregarAlCarrito(id, nombre, precio, urlImagen ?? '') : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: disponible ? AppTheme.cafeMedio : Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(disponible ? 'Agregar' : 'Agotado', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _agregarAlCarrito(String id, String nombre, double precio, String urlImagen) async {
    await _carritoService.agregar(id, nombre, precio, urlImagen);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ $nombre agregado'), backgroundColor: AppTheme.cafeMedio, behavior: SnackBarBehavior.floating),
      );
    }
  }
}