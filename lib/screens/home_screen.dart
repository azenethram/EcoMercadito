
import 'package:flutter/material.dart';
import '../models/shop_data.dart';
import '../widgets/product_card.dart';

// COLORES PRINCIPALES.
const verde = Color(0xFF15966B);
const verdeOscuro = Color(0xFF075B43);
const verdeClaro = Color(0xFFE1F7EC);
const fondo = Color(0xFFF0F8F4);
const textoPrincipal = Color(0xFF263746);
const grisTexto = Color(0xFF82908A);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FCF9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 18,
        title: const Row(
          children: [
            Icon(Icons.eco_rounded, color: verde, size: 30),
            SizedBox(width: 9),
            Text(
              'EcoMercadito',
              style: TextStyle(
                color: verdeOscuro,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mi carrito',
            onPressed: () => Navigator.pushNamed(context, '/cart'),
            icon: const Icon(
              Icons.shopping_bag_outlined,
              color: verdeOscuro,
              size: 25,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _crearMenu(context),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF7FCF8),
                    Color(0xFFEDF8F1),
                    Color(0xFFF4FAF6),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: FondoMercaditoPainter(),
              ),
            ),
          ),
          ListView(
            padding: const EdgeInsets.only(bottom: 25),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bannerBienvenida(context),
                      _tarjetaUbicacion(),

                      // BUSCADOR.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                        child: TextField(
                          readOnly: true,
                          onTap: () {
                            Navigator.pushNamed(context, '/products');
                          },
                          decoration: InputDecoration(
                            hintText: '¿Qué estás buscando?',
                            hintStyle: const TextStyle(
                              color: grisTexto,
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: verde,
                            ),
                            suffixIcon: const Icon(
                              Icons.tune_rounded,
                              color: verde,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 17,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(17),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(17),
                              borderSide: const BorderSide(
                                color: Color(0xFFE5EEE8),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // CATEGORÍAS.
                      _titulo(
                        'Explora categorías',
                        'Encuentra lo que necesitas',
                        () => Navigator.pushNamed(context, '/products'),
                      ),
                      SizedBox(
                        height: 120,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          scrollDirection: Axis.horizontal,
                          children: [
                            _categoria(
                              Icons.eco_rounded,
                              'Frutas',
                              1,
                              context,
                            ),
                            _categoria(
                              Icons.grass_rounded,
                              'Verduras',
                              1,
                              context,
                            ),
                            _categoria(
                              Icons.bakery_dining_rounded,
                              'Panadería',
                              2,
                              context,
                            ),
                            _categoria(
                              Icons.local_grocery_store_rounded,
                              'Abarrotes',
                              5,
                              context,
                            ),
                            _categoria(
                              Icons.local_drink_rounded,
                              'Bebidas',
                              6,
                              context,
                            ),
                          ],
                        ),
                      ),

                      // TIENDAS CERCANAS.
                      _titulo(
                        'Tiendas cercanas',
                        'Conoce los negocios de tu comunidad',
                        () => Navigator.pushNamed(context, '/stores'),
                      ),
                      if (shops.isEmpty)
                        _mensajeVacio(
                          Icons.storefront_outlined,
                          'Todavía no hay tiendas disponibles',
                        )
                      else
                        ...shops.map(
                          (shop) => _tarjetaTienda(context, shop),
                        ),

                      // PRODUCTOS POPULARES.
                      _titulo(
                        'Productos populares',
                        'Encuentra tus favoritos',
                        () => Navigator.pushNamed(context, '/products'),
                      ),
                      if (products.isEmpty)
                        _mensajeVacio(
                          Icons.shopping_basket_outlined,
                          'Todavía no hay productos disponibles',
                        )
                      else
                        SizedBox(
                          height: 235,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            children: products.map(
                              (product) => SizedBox(
                                width: 170,
                                child: ProductCard(product: product),
                              ),
                            ).toList(),
                          ),
                        ),

                      _tarjetaComercioLocal(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),

      // NAVEGACIÓN INFERIOR.
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFFFAFDFB),
        indicatorColor: const Color(0xFFCDEEDB),
        elevation: 3,
        selectedIndex: 0,
        onDestinationSelected: (index) {
          final rutas = [
            '/home',
            '/stores',
            '/orders',
            '/profile',
          ];

          if (index != 0) {
            Navigator.pushReplacementNamed(context, rutas[index]);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store_rounded),
            label: 'Tiendas',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  // BANNER PRINCIPAL.
  Widget _bannerBienvenida(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            verdeOscuro,
            verde,
            Color(0xFF36A978),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: verde.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final mostrarIcono = constraints.maxWidth > 330;

          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¡Hola! Bienvenido 👋',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Compra productos frescos y apoya '
                      'a los negocios de tu comunidad.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/products');
                      },
                      icon: const Icon(
                        Icons.shopping_basket_outlined,
                        size: 18,
                      ),
                      label: const Text('Explorar productos'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: verde,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (mostrarIcono) ...[
                const SizedBox(width: 8),
                _ilustracionCanasta(),
              ],
            ],
          );
        },
      ),
    );
  }

  // ILUSTRACIÓN DE CANASTA.
  Widget _ilustracionCanasta() {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 94,
            height: 78,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
          ),
          const Positioned(
            top: 5,
            left: 24,
            child: Text('🥬', style: TextStyle(fontSize: 35)),
          ),
          const Positioned(
            top: 13,
            right: 13,
            child: Text('🍅', style: TextStyle(fontSize: 31)),
          ),
          const Positioned(
            top: 0,
            right: 39,
            child: Text('🥕', style: TextStyle(fontSize: 31)),
          ),
          const Positioned(
            bottom: 5,
            left: 23,
            child: Icon(
              Icons.shopping_basket_rounded,
              color: Color(0xFFFFD18B),
              size: 76,
            ),
          ),
          const Positioned(
            bottom: 14,
            right: 12,
            child: Text('🍊', style: TextStyle(fontSize: 27)),
          ),
        ],
      ),
    );
  }

  // COLORES DE CATEGORÍAS.
  Color _colorCategoria(String nombre) {
    switch (nombre) {
      case 'Frutas':
        return const Color(0xFFE86D68);
      case 'Verduras':
        return const Color(0xFF43A96B);
      case 'Panadería':
        return const Color(0xFFD9953B);
      case 'Abarrotes':
        return const Color(0xFF399BD0);
      case 'Bebidas':
        return const Color(0xFF9872C9);
      default:
        return verde;
    }
  }

  // TARJETA DE UBICACIÓN.
  Widget _tarjetaUbicacion() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8F0EA)),
      ),
      child: const Row(
        children: [
          Icon(Icons.location_on_rounded, color: verde, size: 27),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tu comunidad',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: textoPrincipal,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Encuentra negocios cerca de ti',
                  style: TextStyle(fontSize: 12, color: grisTexto),
                ),
              ],
            ),
          ),
          Icon(Icons.keyboard_arrow_down_rounded, color: verde),
        ],
      ),
    );
  }

  // TÍTULOS DE SECCIONES.
  Widget _titulo(
    String titulo,
    String subtitulo,
    VoidCallback accion,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 23, 18, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: verdeOscuro,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitulo,
                  style: const TextStyle(
                    color: grisTexto,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: accion,
            child: const Text(
              'Ver todo',
              style: TextStyle(
                color: verde,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CATEGORÍAS: ENVÍAN EL ID REAL A PRODUCTS SCREEN.
  Widget _categoria(
    IconData icono,
    String nombre,
    int categoriaId,
    BuildContext context,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/products',
          arguments: categoriaId,
        );
      },
      child: Container(
        width: 88,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          children: [
            Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: const Color(0xFFE8F0EA)),
                boxShadow: [
                  BoxShadow(
                    color: verde.withValues(alpha: 0.08),
                    blurRadius: 9,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                icono,
                color: _colorCategoria(nombre),
                size: 32,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              nombre,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textoPrincipal,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TARJETAS DE TIENDAS.
  Widget _tarjetaTienda(BuildContext context, dynamic shop) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Card(
        elevation: 0,
        color: Colors.white,
        shadowColor: Colors.black.withValues(alpha: 0.04),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: const BorderSide(color: Color(0xFFE8F0EA)),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 9,
          ),
          leading: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: verdeClaro,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: verde,
              size: 29,
            ),
          ),
          title: Text(
            shop.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: textoPrincipal,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${shop.category} · ${shop.distance}',
              style: const TextStyle(
                fontSize: 12,
                color: grisTexto,
              ),
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: verde,
          ),
          onTap: () {
            Navigator.pushNamed(context, '/stores');
          },
        ),
      ),
    );
  }

  // MENSAJE CUANDO NO HAY DATOS.
  Widget _mensajeVacio(IconData icono, String mensaje) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: [
          Icon(icono, color: verde, size: 35),
          const SizedBox(height: 9),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: grisTexto,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // TARJETA DE COMERCIO LOCAL.
  Widget _tarjetaComercioLocal() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 25, 16, 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE5F8EC),
            Color(0xFFD7F2E3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFCBEAD7)),
        boxShadow: [
          BoxShadow(
            color: verde.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: const Column(
        children: [
          Icon(Icons.favorite_rounded, color: verde, size: 34),
          SizedBox(height: 11),
          Text(
            'Apoyamos el comercio local',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: verdeOscuro,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Compra local, consume fresco y '
            'fortalece tu comunidad.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textoPrincipal,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // MENÚ LATERAL.
  Widget _crearMenu(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  verdeOscuro,
                  verde,
                  Color(0xFF36A978),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(
                  Icons.eco_rounded,
                  size: 43,
                  color: Colors.white,
                ),
                const SizedBox(height: 10),
                const Text(
                  'EcoMercadito',
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Compra cerca, apoya lo local.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          _opcion(context, Icons.home_rounded, 'Inicio', '/home'),
          _opcion(context, Icons.store_rounded, 'Tiendas', '/stores'),
          _opcion(
            context,
            Icons.shopping_basket_rounded,
            'Productos',
            '/products',
          ),
          _opcion(
            context,
            Icons.shopping_bag_rounded,
            'Carrito',
            '/cart',
          ),
          _opcion(
            context,
            Icons.receipt_long_rounded,
            'Mis pedidos',
            '/orders',
          ),
          _opcion(
            context,
            Icons.person_rounded,
            'Mi perfil',
            '/profile',
          ),
        ],
      ),
    );
  }

  // OPCIONES DEL MENÚ.
  Widget _opcion(
    BuildContext context,
    IconData icono,
    String texto,
    String ruta,
  ) {
    return ListTile(
      leading: Icon(icono, color: verde),
      title: Text(
        texto,
        style: const TextStyle(
          color: textoPrincipal,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: grisTexto,
      ),
      onTap: () {
        Navigator.pop(context);

        if (ruta != '/home') {
          Navigator.pushNamed(context, ruta);
        }
      },
    );
  }
}

// FONDO DECORATIVO CON HOJAS Y ONDAS.
class FondoMercaditoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ondaPaint = Paint()..style = PaintingStyle.fill;

    // ONDA SUPERIOR.
    ondaPaint.color = const Color(0xFFBDEBD0).withValues(alpha: 0.34);

    final ondaSuperior = Path()
      ..moveTo(0, size.height * 0.30)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.22,
        size.width * 0.43,
        size.height * 0.31,
      )
      ..quadraticBezierTo(
        size.width * 0.70,
        size.height * 0.43,
        size.width,
        size.height * 0.27,
      )
      ..lineTo(size.width, size.height * 0.39)
      ..quadraticBezierTo(
        size.width * 0.65,
        size.height * 0.53,
        size.width * 0.39,
        size.height * 0.40,
      )
      ..quadraticBezierTo(
        size.width * 0.17,
        size.height * 0.31,
        0,
        size.height * 0.43,
      )
      ..close();

    canvas.drawPath(ondaSuperior, ondaPaint);

    // ONDA INFERIOR.
    ondaPaint.color = const Color(0xFFA7DDB8).withValues(alpha: 0.25);

    final ondaInferior = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.27,
        size.height * 0.68,
        size.width * 0.52,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.91,
        size.width,
        size.height * 0.75,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(ondaInferior, ondaPaint);

    // RAMAS DECORATIVAS.
    _dibujarRama(canvas, Offset(22, size.height * 0.48), 1.0);
    _dibujarRama(canvas, Offset(size.width - 20, size.height * 0.68), -1.0);
  }

  // DIBUJA LAS HOJAS DEL FONDO.
  void _dibujarRama(
    Canvas canvas,
    Offset origen,
    double direccion,
  ) {
    final tallo = Paint()
      ..color = const Color(0xFF45A978).withValues(alpha: 0.42)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      origen,
      Offset(
        origen.dx + 48 * direccion,
        origen.dy - 88,
      ),
      tallo,
    );

    final hoja = Paint()
      ..color = const Color(0xFF55B77D).withValues(alpha: 0.30)
      ..style = PaintingStyle.fill;

    final posiciones = [
      Offset(origen.dx + 13 * direccion, origen.dy - 22),
      Offset(origen.dx + 30 * direccion, origen.dy - 51),
      Offset(origen.dx + 45 * direccion, origen.dy - 78),
    ];

    for (var i = 0; i < posiciones.length; i++) {
      canvas.save();

      canvas.translate(
        posiciones[i].dx,
        posiciones[i].dy,
      );

      canvas.rotate(
        direccion * (i.isEven ? -0.65 : 0.65),
      );

      final forma = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(27, -28, 45, -4)
        ..quadraticBezierTo(23, 13, 0, 0)
        ..close();

      canvas.drawPath(forma, hoja);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
