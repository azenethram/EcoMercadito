
import 'package:flutter/material.dart';
import '../services/cart_service.dart';

// COLORES DE ECOMERCADITO.
const Color verdeCarrito = Color(0xFFC5FBEF);
const Color verdePrincipalCarrito = Color(0xFF16865B);
const Color verdeOscuroCarrito = Color(0xFF075B43);
const Color textoCarrito = Color(0xFF263746);
const Color fondoCarrito = Color(0xFFF2F9F5);
const Color grisCarrito = Color(0xFF82908A);

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService cartService = CartService();

  List<Map<String, dynamic>> carrito = [];

  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarCarrito();
  }

  // OBTENER PRODUCTOS DEL CARRITO.
  Future<void> cargarCarrito() async {
    if (mounted) {
      setState(() {
        cargando = true;
        error = null;
      });
    }

    try {
      final respuesta = await cartService.obtenerProductos();

      if (!mounted) return;

      setState(() {
        carrito = respuesta;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        cargando = false;
      });
    }
  }

  // OBTENER PRECIO DEL PRODUCTO.
  double obtenerPrecio(Map<String, dynamic> producto) {
    return double.tryParse(producto['precio'].toString()) ?? 0;
  }

  // CALCULAR SUBTOTAL.
  double get subtotal {
    return carrito.fold(0.0, (total, detalle) {
      final producto = detalle['productos'];

      if (producto == null) return total;

      return total +
          obtenerPrecio(Map<String, dynamic>.from(producto)) *
              (detalle['cantidad'] as num).toInt();
    });
  }

  // CALCULAR CANTIDAD TOTAL DE ARTÍCULOS.
  int get cantidadTotal {
    return carrito.fold(
      0,
      (total, detalle) =>
          total + (detalle['cantidad'] as num).toInt(),
    );
  }

  // ACTUALIZAR CANTIDAD.
  Future<void> cambiarCantidad(int detalleId, int cantidad) async {
    try {
      await cartService.cambiarCantidad(detalleId, cantidad);
      await cargarCarrito();
    } catch (e) {
      mostrarMensaje(
        'No se pudo actualizar la cantidad: $e',
        error: true,
      );
    }
  }

  // ELIMINAR PRODUCTO.
  Future<void> eliminarProducto(int detalleId) async {
    try {
      await cartService.eliminarProducto(detalleId);
      await cargarCarrito();

      if (mounted) {
        mostrarMensaje('Producto eliminado del carrito.');
      }
    } catch (e) {
      mostrarMensaje(
        'No se pudo eliminar el producto: $e',
        error: true,
      );
    }
  }

  // MOSTRAR MENSAJES.
  void mostrarMensaje(String mensaje, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor:
            error ? Colors.red : verdePrincipalCarrito,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // CONTINUAR A PAGO.
  void continuarCompra() {
    if (carrito.isEmpty) {
      mostrarMensaje('Tu carrito está vacío.');
      return;
    }

    Navigator.pushNamed(
      context,
      '/payment',
      arguments: subtotal,
    );
  }

  // CONFIRMAR ELIMINACIÓN.
  Future<void> confirmarEliminar(int detalleId, String nombre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Eliminar producto',
            style: TextStyle(
              color: verdeOscuroCarrito,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text('¿Deseas eliminar "$nombre" de tu carrito?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: grisCarrito),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await eliminarProducto(detalleId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoCarrito,

      // ENCABEZADO.
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FCF9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(
              Icons.shopping_bag_rounded,
              color: verdePrincipalCarrito,
              size: 26,
            ),
            SizedBox(width: 9),
            Text(
              'Mi carrito',
              style: TextStyle(
                color: textoCarrito,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: cargarCarrito,
            icon: const Icon(
              Icons.refresh_rounded,
              color: verdePrincipalCarrito,
            ),
            tooltip: 'Actualizar carrito',
          ),
          const SizedBox(width: 7),
        ],
      ),

      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: FondoCarritoPainter(),
              ),
            ),
          ),

          if (cargando)
            const Center(
              child: CircularProgressIndicator(
                color: verdePrincipalCarrito,
              ),
            )
          else if (error != null)
            _pantallaError()
          else if (carrito.isEmpty)
            _carritoVacio()
          else
            _contenidoCarrito(),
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

          Navigator.pushReplacementNamed(
            context,
            rutas[index],
          );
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

  // CONTENIDO PRINCIPAL DEL CARRITO.
  Widget _contenidoCarrito() {
    return RefreshIndicator(
      color: verdePrincipalCarrito,
      onRefresh: cargarCarrito,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 25),
        children: [
          _bannerCarrito(),

          // TÍTULO DE PRODUCTOS.
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 23, 19, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tus productos',
                        style: TextStyle(
                          color: verdeOscuroCarrito,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Revisa lo que elegiste',
                        style: TextStyle(
                          color: grisCarrito,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: verdeCarrito,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$cantidadTotal artículos',
                    style: const TextStyle(
                      color: verdeOscuroCarrito,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // PRODUCTOS.
          ...carrito.map((detalle) {
            if (detalle['productos'] == null) {
              return const SizedBox.shrink();
            }

            final producto = Map<String, dynamic>.from(
              detalle['productos'],
            );

            final int detalleId = (detalle['id'] as num).toInt();

            final int cantidad =
                (detalle['cantidad'] as num).toInt();

            final String nombre =
                producto['nombre']?.toString() ?? 'Producto';

            final String tienda =
                producto['tiendas']?['nombre']?.toString() ??
                    'Tienda local';

            final String? imagen =
                producto['imagen_url']?.toString();

            final double precio = obtenerPrecio(producto);

            return _tarjetaProducto(
              detalleId: detalleId,
              nombre: nombre,
              tienda: tienda,
              imagen: imagen,
              precio: precio,
              cantidad: cantidad,
            );
          }),

          // RESUMEN DE COMPRA.
          _resumenCompra(),
        ],
      ),
    );
  }

  // BANNER.
  Widget _bannerCarrito() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 17, 16, 8),
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            verdeOscuroCarrito,
            verdePrincipalCarrito,
            Color(0xFF39A879),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: verdePrincipalCarrito.withValues(alpha: 0.18),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Tu compra está cerca! 🛍️',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'Revisa tus productos y prepara '
                  'tu pedido de comercio local.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.shopping_basket_rounded,
            color: Color(0xFFFFD18B),
            size: 65,
          ),
        ],
      ),
    );
  }

  // TARJETA DE PRODUCTO.
  Widget _tarjetaProducto({
    required int detalleId,
    required String nombre,
    required String tienda,
    required String? imagen,
    required double precio,
    required int cantidad,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 7,
      ),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFE5EFE8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // IMAGEN.
          Container(
            width: 91,
            height: 100,
            decoration: BoxDecoration(
              color: verdeCarrito,
              borderRadius: BorderRadius.circular(17),
            ),
            clipBehavior: Clip.antiAlias,
            child: imagen != null && imagen.isNotEmpty
                ? Image.network(
                    imagen,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) {
                      return const Icon(
                        Icons.shopping_bag_rounded,
                        color: verdePrincipalCarrito,
                        size: 40,
                      );
                    },
                  )
                : const Icon(
                    Icons.shopping_bag_rounded,
                    color: verdePrincipalCarrito,
                    size: 40,
                  ),
          ),

          const SizedBox(width: 13),

          // INFORMACIÓN.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textoCarrito,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    const Icon(
                      Icons.storefront_outlined,
                      size: 13,
                      color: grisCarrito,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        tienda,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: grisCarrito,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                Text(
                  '\$${(precio * cantidad).toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: verdePrincipalCarrito,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 9),

                // CONTROLES DE CANTIDAD.
                Row(
                  children: [
                    _botonCantidad(
                      Icons.remove_rounded,
                      cantidad > 1
                          ? () => cambiarCantidad(
                                detalleId,
                                cantidad - 1,
                              )
                          : null,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                      ),
                      child: Text(
                        '$cantidad',
                        style: const TextStyle(
                          color: textoCarrito,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),

                    _botonCantidad(
                      Icons.add_rounded,
                      () => cambiarCantidad(
                        detalleId,
                        cantidad + 1,
                      ),
                    ),

                    const Spacer(),

                    IconButton(
                      onPressed: () {
                        confirmarEliminar(detalleId, nombre);
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                        size: 23,
                      ),
                      tooltip: 'Eliminar producto',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BOTONES PARA CAMBIAR CANTIDAD.
  Widget _botonCantidad(
    IconData icono,
    VoidCallback? accion,
  ) {
    return InkWell(
      onTap: accion,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 31,
        height: 31,
        decoration: BoxDecoration(
          color: accion == null
              ? const Color(0xFFF0F2F0)
              : verdeCarrito,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(
          icono,
          color: accion == null
              ? Colors.grey
              : verdePrincipalCarrito,
          size: 19,
        ),
      ),
    );
  }

  // RESUMEN DE COMPRA.
  Widget _resumenCompra() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFE5EFE8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.receipt_long_rounded,
                color: verdePrincipalCarrito,
                size: 23,
              ),
              SizedBox(width: 9),
              Text(
                'Resumen de compra',
                style: TextStyle(
                  color: verdeOscuroCarrito,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 19),

          _filaResumen(
            'Productos ($cantidadTotal)',
            '\$${subtotal.toStringAsFixed(2)}',
          ),

          _filaResumen(
            'Entrega',
            'Por confirmar',
          ),

          const Divider(
            height: 27,
            color: Color(0xFFE5EFE8),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  color: textoCarrito,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '\$${subtotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: verdePrincipalCarrito,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // BOTÓN DE PAGO.
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              onPressed: continuarCompra,
              icon: const Icon(
                Icons.shopping_bag_rounded,
                size: 21,
              ),
              label: const Text(
                'Continuar con el pedido',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: verdePrincipalCarrito,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.eco_rounded,
                  color: verdePrincipalCarrito,
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  'Gracias por apoyar el comercio local',
                  style: TextStyle(
                    color: grisCarrito,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FILAS DEL RESUMEN.
  Widget _filaResumen(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: grisCarrito,
              fontSize: 13,
            ),
          ),
          Text(
            valor,
            style: const TextStyle(
              color: textoCarrito,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // CARRITO VACÍO.
  Widget _carritoVacio() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 155,
              height: 155,
              decoration: const BoxDecoration(
                color: verdeCarrito,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_basket_outlined,
                color: verdePrincipalCarrito,
                size: 85,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Tu carrito está vacío',
              style: TextStyle(
                color: verdeOscuroCarrito,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Todavía no has agregado productos. '
              'Explora nuestro mercadito y encuentra '
              'algo que te guste.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: grisCarrito,
                fontSize: 14,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 23),

            SizedBox(
              height: 51,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/products');
                },
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Explorar productos'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: verdePrincipalCarrito,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PANTALLA DE ERROR.
  Widget _pantallaError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.red,
              size: 60,
            ),
            const SizedBox(height: 15),
            const Text(
              'No se pudo cargar el carrito',
              style: TextStyle(
                color: textoCarrito,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              error ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: grisCarrito,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: cargarCarrito,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: verdePrincipalCarrito,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// FONDO DECORATIVO.
class FondoCarritoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFBDEBD0).withValues(alpha: 0.23);

    final onda = Path()
      ..moveTo(0, size.height * 0.20)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.12,
        size.width,
        size.height * 0.22,
      )
      ..lineTo(size.width, size.height * 0.34)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.26,
        0,
        size.height * 0.36,
      )
      ..close();

    canvas.drawPath(onda, pintura);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
