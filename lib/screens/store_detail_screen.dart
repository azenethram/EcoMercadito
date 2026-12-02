
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

// COLORES DE ECOMERCADITO.
const Color verdeDetalle = Color(0xFFC5FBEF);
const Color verdePrincipalDetalle = Color(0xFF16865B);
const Color verdeOscuroDetalle = Color(0xFF075B43);
const Color textoDetalle = Color(0xFF263746);
const Color fondoDetalle = Color(0xFFF2F9F5);
const Color grisDetalle = Color(0xFF82908A);
const Color amarilloEstrella = Color(0xFFFFB52E);

class StoreDetailScreen extends StatefulWidget {
  final Map<String, dynamic> tienda;

  const StoreDetailScreen({
    super.key,
    required this.tienda,
  });

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  final supabase = Supabase.instance.client;

  late Future<List<Map<String, dynamic>>> productosFuture;
  late Future<List<Map<String, dynamic>>> resenasFuture;

  @override
  void initState() {
    super.initState();
    productosFuture = obtenerProductos();
    resenasFuture = obtenerResenas();
  }

  // PRODUCTOS DE LA TIENDA.
  Future<List<Map<String, dynamic>>> obtenerProductos() async {
    final tiendaId = widget.tienda['id'];

    final respuesta = await supabase
        .from('productos')
        .select()
        .eq('tienda_id', tiendaId)
        .eq('estado', true)
        .order('nombre', ascending: true);

    return List<Map<String, dynamic>>.from(respuesta);
  }

  // RESEÑAS DE LOS PRODUCTOS DE ESTA TIENDA.
  Future<List<Map<String, dynamic>>> obtenerResenas() async {
    final tiendaId = widget.tienda['id'];

    // Obtenemos los productos que pertenecen a esta tienda.
    final productos = await supabase
        .from('productos')
        .select('id')
        .eq('tienda_id', tiendaId);

    final listaProductos =
        List<Map<String, dynamic>>.from(productos);

    if (listaProductos.isEmpty) {
      return [];
    }

    final idsProductos = listaProductos
        .map((producto) => producto['id'])
        .toList();

    // IMPORTANTE:
    // Los nombres reales de las columnas son sin acentos.
    final respuesta = await supabase
        .from('resenas')
        .select(
          'id, usuario_id, producto_id, calificacion, comentario, fecha_creacion',
        )
        .inFilter('producto_id', idsProductos)
        .order('fecha_creacion', ascending: false);

    return List<Map<String, dynamic>>.from(respuesta);
  }

  // ACTUALIZAR INFORMACIÓN.
  Future<void> actualizar() async {
    setState(() {
      productosFuture = obtenerProductos();
      resenasFuture = obtenerResenas();
    });

    await Future.wait([
      productosFuture,
      resenasFuture,
    ]);
  }

  // ABRIR GOOGLE MAPS.
  Future<void> abrirMapa() async {
    final direccion =
        widget.tienda['direccion']?.toString() ?? '';

    if (direccion.trim().isEmpty) {
      mostrarMensaje('Esta tienda no tiene una dirección registrada.');
      return;
    }

    final url = Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': direccion},
    );

    try {
      final abierto = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!abierto && mounted) {
        mostrarMensaje('No se pudo abrir Google Maps.');
      }
    } catch (e) {
      if (mounted) {
        mostrarMensaje('Ocurrió un problema al abrir Google Maps.');
      }
    }
  }

  // LLAMAR A LA TIENDA.
  Future<void> llamarTienda() async {
    final telefono =
        widget.tienda['telefono']?.toString() ?? '';

    if (telefono.trim().isEmpty) {
      mostrarMensaje('Esta tienda no tiene teléfono registrado.');
      return;
    }

    try {
      final url = Uri(scheme: 'tel', path: telefono);
      final abierto = await launchUrl(url);

      if (!abierto && mounted) {
        mostrarMensaje('No se pudo iniciar la llamada.');
      }
    } catch (e) {
      if (mounted) {
        mostrarMensaje('No se pudo abrir la aplicación de llamadas.');
      }
    }
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // CALCULAR PROMEDIO DE CALIFICACIONES.
  double calcularPromedio(
    List<Map<String, dynamic>> resenas,
  ) {
    if (resenas.isEmpty) return 0;

    final suma = resenas.fold<double>(
      0,
      (total, resena) {
        final valor =
            (resena['calificacion'] as num?)?.toDouble() ?? 0;
        return total + valor;
      },
    );

    return suma / resenas.length;
  }

  @override
  Widget build(BuildContext context) {
    final tienda = widget.tienda;

    final nombre = tienda['nombre']?.toString() ?? 'Tienda';
    final descripcion =
        tienda['descripcion']?.toString() ??
        'Conoce este negocio local.';
    final direccion =
        tienda['direccion']?.toString() ??
        'Dirección no registrada';
    final telefono =
        tienda['telefono']?.toString() ??
        'Teléfono no registrado';
    final imagen = tienda['imagen_url']?.toString() ?? '';

    return Scaffold(
      backgroundColor: fondoDetalle,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Detalle de tienda',
          style: TextStyle(
            color: textoDetalle,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        iconTheme: const IconThemeData(
          color: verdePrincipalDetalle,
        ),
      ),
      body: RefreshIndicator(
        color: verdePrincipalDetalle,
        onRefresh: actualizar,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            _portada(imagen),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    style: const TextStyle(
                      color: verdeOscuroDetalle,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    descripcion,
                    style: const TextStyle(
                      color: grisDetalle,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            _tarjetaInformacion(
              icono: Icons.location_on_rounded,
              titulo: 'Dirección',
              contenido: direccion,
              textoBoton: 'Ver ubicación en Google Maps',
              accion: abrirMapa,
            ),

            _tarjetaInformacion(
              icono: Icons.phone_rounded,
              titulo: 'Teléfono',
              contenido: telefono,
              textoBoton: 'Llamar a la tienda',
              accion: llamarTienda,
            ),

            _tituloSeccion(
              'Productos de esta tienda',
              'Descubre lo que ofrece este negocio',
            ),

            FutureBuilder<List<Map<String, dynamic>>>(
              future: productosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return _cargando();
                }

                if (snapshot.hasError) {
                  debugPrint(
                    'ERROR PRODUCTOS: ${snapshot.error}',
                  );

                  return _estado(
                    Icons.error_outline,
                    'No se pudieron cargar los productos.',
                  );
                }

                final productos = snapshot.data ?? [];

                if (productos.isEmpty) {
                  return _estado(
                    Icons.shopping_basket_outlined,
                    'Esta tienda todavía no tiene productos disponibles.',
                  );
                }

                return Column(
                  children: productos
                      .map((producto) => _tarjetaProducto(producto))
                      .toList(),
                );
              },
            ),

            _tituloSeccion(
              'Calificaciones y opiniones',
              'Conoce las experiencias de otros clientes',
            ),

            FutureBuilder<List<Map<String, dynamic>>>(
              future: resenasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return _cargando();
                }

                if (snapshot.hasError) {
                  debugPrint(
                    'ERROR AL CARGAR RESEÑAS: ${snapshot.error}',
                  );

                  return _errorResenas();
                }

                final resenas = snapshot.data ?? [];

                if (resenas.isEmpty) {
                  return _estado(
                    Icons.rate_review_outlined,
                    'Esta tienda todavía no tiene opiniones.',
                  );
                }

                final promedio = calcularPromedio(resenas);

                return Column(
                  children: [
                    _resumenCalificaciones(
                      promedio,
                      resenas.length,
                    ),
                    ...resenas.map(_tarjetaResena),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // PORTADA DE LA TIENDA.
  Widget _portada(String imagen) {
    return SizedBox(
      height: 205,
      width: double.infinity,
      child: imagen.isNotEmpty
          ? Image.network(
              imagen,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _imagenPredeterminada(),
            )
          : _imagenPredeterminada(),
    );
  }

  Widget _imagenPredeterminada() {
    return Container(
      color: verdeDetalle,
      child: const Center(
        child: Icon(
          Icons.storefront_rounded,
          color: verdePrincipalDetalle,
          size: 85,
        ),
      ),
    );
  }

  // TARJETAS DE INFORMACIÓN.
  Widget _tarjetaInformacion({
    required IconData icono,
    required String titulo,
    required String contenido,
    required String textoBoton,
    required VoidCallback accion,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 7, 16, 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: const BoxDecoration(
              color: verdeDetalle,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icono,
              color: verdePrincipalDetalle,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: textoDetalle,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contenido,
                  style: const TextStyle(
                    color: grisDetalle,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 7),
                InkWell(
                  onTap: accion,
                  child: Text(
                    textoBoton,
                    style: const TextStyle(
                      color: verdePrincipalDetalle,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TÍTULOS DE SECCIONES.
  Widget _tituloSeccion(String titulo, String subtitulo) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: verdeOscuroDetalle,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitulo,
            style: const TextStyle(
              color: grisDetalle,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // TARJETAS COMPACTAS DE PRODUCTOS.
  Widget _tarjetaProducto(Map<String, dynamic> producto) {
    final nombre = producto['nombre']?.toString() ?? 'Producto';
    final descripcion = producto['descripcion']?.toString() ?? '';
    final precio = (producto['precio'] as num?)?.toDouble() ?? 0;
    final existencia =
        (producto['existencia'] as num?)?.toInt() ?? 0;
    final imagen = producto['imagen_url']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 4,
      ),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 58,
              height: 58,
              color: verdeDetalle,
              child: imagen.isNotEmpty
                  ? Image.network(
                      imagen,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(
                        Icons.shopping_basket_outlined,
                        color: verdePrincipalDetalle,
                        size: 27,
                      ),
                    )
                  : const Icon(
                      Icons.shopping_basket_outlined,
                      color: verdePrincipalDetalle,
                      size: 27,
                    ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textoDetalle,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (descripcion.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    descripcion,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: grisDetalle,
                      fontSize: 10,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                      '\$${precio.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: verdePrincipalDetalle,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      existencia > 0
                          ? 'Disponible: $existencia'
                          : 'Agotado',
                      style: TextStyle(
                        color: existencia > 0
                            ? verdePrincipalDetalle
                            : Colors.red,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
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

  // RESUMEN DE CALIFICACIONES.
  Widget _resumenCalificaciones(
    double promedio,
    int cantidad,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            verdePrincipalDetalle,
            verdeOscuroDetalle,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: verdePrincipalDetalle.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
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
                  'Calificación promedio',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                      promedio.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.star_rounded,
                      color: amarilloEstrella,
                      size: 32,
                    ),
                  ],
                ),
                _estrellas(promedio, tamano: 19),
                const SizedBox(height: 6),
                Text(
                  '$cantidad ${cantidad == 1 ? 'opinión' : 'opiniones'}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.reviews_rounded,
            color: Colors.white24,
            size: 65,
          ),
        ],
      ),
    );
  }

  // ESTRELLAS DE CALIFICACIÓN.
  Widget _estrellas(
    double calificacion, {
    double tamano = 18,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < calificacion.round()
              ? Icons.star_rounded
              : Icons.star_outline_rounded,
          color: amarilloEstrella,
          size: tamano,
        );
      }),
    );
  }

  // TARJETAS DE RESEÑAS.
  Widget _tarjetaResena(Map<String, dynamic> resena) {
    // IMPORTANTE: columna real sin acento.
    final calificacion =
        ((resena['calificacion'] as num?)?.toInt() ?? 0)
            .clamp(0, 5);

    final comentario =
        resena['comentario']?.toString().trim() ?? '';

    // IMPORTANTE: columna real sin acento.
    final fecha = DateTime.tryParse(
      resena['fecha_creacion']?.toString() ?? '',
    );

    final fechaTexto = fecha == null
        ? 'Fecha no disponible'
        : '${fecha.day.toString().padLeft(2, '0')}/'
            '${fecha.month.toString().padLeft(2, '0')}/'
            '${fecha.year}';

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE5F0E9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: const BoxDecoration(
                  color: verdeDetalle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: verdePrincipalDetalle,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cliente de EcoMercadito',
                      style: TextStyle(
                        color: textoDetalle,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Opinión de producto',
                      style: TextStyle(
                        color: grisDetalle,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                fechaTexto,
                style: const TextStyle(
                  color: grisDetalle,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              _estrellas(
                calificacion.toDouble(),
                tamano: 20,
              ),
              const SizedBox(width: 7),
              Text(
                '$calificacion/5',
                style: const TextStyle(
                  color: textoDetalle,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            comentario.isEmpty ? 'Sin comentario.' : comentario,
            style: const TextStyle(
              color: textoDetalle,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // MENSAJE DE ERROR DE RESEÑAS.
  Widget _errorResenas() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFFFE0D8),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.deepOrange,
            size: 35,
          ),
          SizedBox(height: 9),
          Text(
            'No se pudieron cargar las reseñas.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textoDetalle,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Comprueba los permisos de lectura de la tabla resenas en Supabase.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: grisDetalle,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // INDICADOR DE CARGA.
  Widget _cargando() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(22),
        child: CircularProgressIndicator(
          color: verdePrincipalDetalle,
          strokeWidth: 3,
        ),
      ),
    );
  }

  // ESTADOS VACÍOS.
  Widget _estado(IconData icono, String mensaje) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            icono,
            color: verdePrincipalDetalle,
            size: 35,
          ),
          const SizedBox(height: 10),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: grisDetalle,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
