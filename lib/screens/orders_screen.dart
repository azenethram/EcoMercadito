
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// COLORES DE ECOMERCADITO.
const Color verdePedidos = Color(0xFFC5FBEF);
const Color verdePrincipalPedidos = Color(0xFF16865B);
const Color verdeOscuroPedidos = Color(0xFF075B43);
const Color textoPedidos = Color(0xFF263746);
const Color fondoPedidos = Color(0xFFF2F9F5);
const Color grisPedidos = Color(0xFF82908A);

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final supabase = Supabase.instance.client;

  late Future<List<Map<String, dynamic>>> pedidosFuture;

  @override
  void initState() {
    super.initState();
    pedidosFuture = obtenerPedidos();
  }

  // OBTENER PEDIDOS DEL USUARIO.
  Future<List<Map<String, dynamic>>> obtenerPedidos() async {
    final usuarioAuth = supabase.auth.currentUser;

    if (usuarioAuth == null) {
      throw Exception('Debes iniciar sesión para consultar tus pedidos.');
    }

    final perfil = await supabase
        .from('usuarios')
        .select('id')
        .eq('auth_uid', usuarioAuth.id)
        .maybeSingle();

    if (perfil == null) {
      throw Exception('No se encontró el perfil del usuario.');
    }

    final usuarioId = perfil['id'];

    final respuesta = await supabase
        .from('pedidos')
        .select('''
          id,
          fecha_pedido,
          estado,
          subtotal,
          costo_envio,
          total,
          detalle_pedido (
            id,
            nombre_producto,
            cantidad,
            precio_unitario,
            subtotal
          )
        ''')
        .eq('usuario_id', usuarioId)
        .order('fecha_pedido', ascending: false);

    return List<Map<String, dynamic>>.from(respuesta);
  }

  // ACTUALIZAR PEDIDOS.
  Future<void> actualizarPedidos() async {
    setState(() {
      pedidosFuture = obtenerPedidos();
    });

    await pedidosFuture;
  }

  // FORMATO DE DINERO.
  String dinero(dynamic cantidad) {
    final valor = double.tryParse(cantidad.toString()) ?? 0;
    return '\$${valor.toStringAsFixed(2)}';
  }

  // FORMATO DE FECHA.
  String formatoFecha(dynamic fecha) {
    if (fecha == null) return 'Fecha no disponible';

    final fechaConvertida = DateTime.tryParse(fecha.toString());

    if (fechaConvertida == null) {
      return 'Fecha no disponible';
    }

    final dia = fechaConvertida.day.toString().padLeft(2, '0');
    final mes = fechaConvertida.month.toString().padLeft(2, '0');
    final anio = fechaConvertida.year;

    return '$dia/$mes/$anio';
  }

  // COLOR SEGÚN EL ESTADO.
  Color colorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'confirmado':
        return Colors.blue;
      case 'enviado':
        return Colors.purple;
      case 'entregado':
        return verdePrincipalPedidos;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // NOMBRE AMIGABLE DEL ESTADO.
  String nombreEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return 'Pendiente';
      case 'confirmado':
        return 'Confirmado';
      case 'enviado':
        return 'Enviado';
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  // ICONO SEGÚN EL ESTADO.
  IconData iconoEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Icons.schedule_rounded;
      case 'confirmado':
        return Icons.check_circle_outline_rounded;
      case 'enviado':
        return Icons.local_shipping_outlined;
      case 'entregado':
        return Icons.task_alt_rounded;
      case 'cancelado':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline_rounded;
    }
  }

  // MOSTRAR DETALLES DEL PEDIDO.
  void mostrarDetalles(Map<String, dynamic> pedido) {
    final detalles = List<Map<String, dynamic>>.from(
      pedido['detalle_pedido'] ?? [],
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Row(
                    children: [
                      Icon(
                        Icons.receipt_long_rounded,
                        color: verdePrincipalPedidos,
                        size: 27,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Detalles del pedido',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: verdeOscuroPedidos,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: fondoPedidos,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pedido #${pedido['id']}',
                          style: const TextStyle(
                            color: textoPedidos,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatoFecha(pedido['fecha_pedido']),
                          style: const TextStyle(
                            color: grisPedidos,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Productos',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: textoPedidos,
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (detalles.isEmpty)
                    const Text(
                      'Este pedido no tiene productos registrados.',
                      style: TextStyle(color: grisPedidos),
                    ),

                  ...detalles.map((producto) {
                    final nombre =
                        producto['nombre_producto'] ?? 'Producto';

                    final cantidad = producto['cantidad'] ?? 0;
                    final precio = producto['precio_unitario'] ?? 0;
                    final subtotal = producto['subtotal'] ?? 0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: fondoPedidos,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 43,
                            height: 43,
                            decoration: BoxDecoration(
                              color: verdePedidos,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              color: verdePrincipalPedidos,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nombre.toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: textoPedidos,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$cantidad x ${dinero(precio)}',
                                  style: const TextStyle(
                                    color: grisPedidos,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            dinero(subtotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: verdeOscuroPedidos,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 10),
                  const Divider(color: Color(0xFFE5EFE8)),
                  const SizedBox(height: 10),

                  _filaTotal(
                    'Subtotal',
                    dinero(pedido['subtotal']),
                  ),

                  _filaTotal(
                    'Costo de envío',
                    dinero(pedido['costo_envio']),
                  ),

                  const Divider(height: 25),

                  _filaTotal(
                    'Total',
                    dinero(pedido['total']),
                    destacado: true,
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verdePrincipalPedidos,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Cerrar detalles',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // FILAS DE TOTALES.
  Widget _filaTotal(
    String titulo,
    String valor, {
    bool destacado = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo,
            style: TextStyle(
              fontWeight:
                  destacado ? FontWeight.bold : FontWeight.normal,
              fontSize: destacado ? 17 : 14,
              color: textoPedidos,
            ),
          ),
          Text(
            valor,
            style: TextStyle(
              fontWeight:
                  destacado ? FontWeight.bold : FontWeight.normal,
              fontSize: destacado ? 20 : 14,
              color: destacado
                  ? verdePrincipalPedidos
                  : textoPedidos,
            ),
          ),
        ],
      ),
    );
  }

  // TARJETA DE CADA PEDIDO.
  Widget tarjetaPedido(Map<String, dynamic> pedido) {
    final estado = pedido['estado']?.toString() ?? 'pendiente';

    final detalles = List<Map<String, dynamic>>.from(
      pedido['detalle_pedido'] ?? [],
    );

    final cantidadProductos = detalles.fold<int>(
      0,
      (total, producto) {
        return total +
            (int.tryParse(producto['cantidad'].toString()) ?? 0);
      },
    );

    final color = colorEstado(estado);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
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
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: verdePedidos,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: verdePrincipalPedidos,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pedido #${pedido['id']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textoPedidos,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatoFecha(pedido['fecha_pedido']),
                      style: const TextStyle(
                        color: grisPedidos,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      iconoEstado(estado),
                      color: color,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      nombreEstado(estado),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: fondoPedidos,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  color: verdePrincipalPedidos,
                  size: 21,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '$cantidadProductos productos',
                    style: const TextStyle(
                      color: textoPedidos,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  dinero(pedido['total']),
                  style: const TextStyle(
                    color: verdeOscuroPedidos,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: () => mostrarDetalles(pedido),
              icon: const Icon(
                Icons.visibility_outlined,
                size: 18,
              ),
              label: const Text('Ver detalles del pedido'),
              style: OutlinedButton.styleFrom(
                foregroundColor: verdePrincipalPedidos,
                side: const BorderSide(
                  color: verdePrincipalPedidos,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BANNER PRINCIPAL.
  Widget _bannerPedidos(int cantidad) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 17, 16, 8),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            verdeOscuroPedidos,
            verdePrincipalPedidos,
            Color(0xFF39A879),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: verdePrincipalPedidos.withValues(alpha: 0.17),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mis compras 🌿',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Tienes $cantidad pedidos registrados. '
                  'Consulta su estado y revisa tus compras.',
                  style: const TextStyle(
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
            Icons.local_shipping_rounded,
            color: Color(0xFFFFD18B),
            size: 65,
          ),
        ],
      ),
    );
  }

  // ESTADO VACÍO.
  Widget _pedidosVacios() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 145,
              height: 145,
              decoration: const BoxDecoration(
                color: verdePedidos,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 75,
                color: verdePrincipalPedidos,
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Aún no tienes pedidos',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: verdeOscuroPedidos,
              ),
            ),

            const SizedBox(height: 9),

            const Text(
              'Cuando realices una compra, aparecerá aquí '
              'para que puedas consultar su estado.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: grisPedidos,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 22),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/home',
                  (route) => false,
                );
              },
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Explorar productos'),
              style: ElevatedButton.styleFrom(
                backgroundColor: verdePrincipalPedidos,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ERROR DE CONSULTA.
  Widget _pantallaError(String mensaje) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.red,
              size: 58,
            ),
            const SizedBox(height: 15),
            const Text(
              'No se pudieron cargar tus pedidos',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textoPedidos,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: grisPedidos,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  pedidosFuture = obtenerPedidos();
                });
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Intentar nuevamente'),
              style: ElevatedButton.styleFrom(
                backgroundColor: verdePrincipalPedidos,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoPedidos,

      // ENCABEZADO.
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FCF9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(
              Icons.receipt_long_rounded,
              color: verdePrincipalPedidos,
              size: 26,
            ),
            SizedBox(width: 9),
            Text(
              'Mis pedidos',
              style: TextStyle(
                color: textoPedidos,
                fontWeight: FontWeight.bold,
                fontSize: 21,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: actualizarPedidos,
            icon: const Icon(
              Icons.refresh_rounded,
              color: verdePrincipalPedidos,
            ),
            tooltip: 'Actualizar pedidos',
          ),
          const SizedBox(width: 7),
        ],
      ),

      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: FondoPedidosPainter(),
              ),
            ),
          ),

          FutureBuilder<List<Map<String, dynamic>>>(
            future: pedidosFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: verdePrincipalPedidos,
                  ),
                );
              }

              if (snapshot.hasError) {
                return _pantallaError(
                  snapshot.error.toString(),
                );
              }

              final pedidos = snapshot.data ?? [];

              if (pedidos.isEmpty) {
                return _pedidosVacios();
              }

              return RefreshIndicator(
                color: verdePrincipalPedidos,
                onRefresh: actualizarPedidos,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 25),
                  children: [
                    _bannerPedidos(pedidos.length),

                    const Padding(
                      padding: EdgeInsets.fromLTRB(19, 23, 19, 5),
                      child: Text(
                        'Historial de compras',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: verdeOscuroPedidos,
                        ),
                      ),
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 19),
                      child: Text(
                        'Consulta el estado y los detalles de tus pedidos.',
                        style: TextStyle(
                          color: grisPedidos,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const SizedBox(height: 17),

                    ...pedidos.map(
                      (pedido) => tarjetaPedido(pedido),
                    ),

                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                      padding: const EdgeInsets.all(19),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2F5E9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.favorite_rounded,
                            color: verdePrincipalPedidos,
                            size: 29,
                          ),
                          SizedBox(height: 8),
                          Text(
                            '¡Gracias por comprar local!',
                            style: TextStyle(
                              color: verdeOscuroPedidos,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Tus compras ayudan a los negocios de tu comunidad.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textoPedidos,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),

      // NAVEGACIÓN INFERIOR.
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFFFAFDFB),
        indicatorColor: const Color(0xFFCDEEDB),
        elevation: 3,
        selectedIndex: 2,
        onDestinationSelected: (index) {
          final rutas = [
            '/home',
            '/stores',
            '/orders',
            '/profile',
          ];

          if (index != 2) {
            Navigator.pushReplacementNamed(
              context,
              rutas[index],
            );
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
}

// FONDO DECORATIVO.
class FondoPedidosPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFBDEBD0).withValues(alpha: 0.22);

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
