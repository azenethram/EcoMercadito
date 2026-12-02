
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'store_detail_screen.dart';

const Color verdeTiendas = Color(0xFFC5FBEF);
const Color verdePrincipalTiendas = Color(0xFF16865B);
const Color verdeOscuroTiendas = Color(0xFF075B43);
const Color textoTiendas = Color(0xFF263746);
const Color fondoTiendas = Color(0xFFF2F9F5);
const Color grisTiendas = Color(0xFF82908A);

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController buscadorController =
      TextEditingController();

  late Future<List<Map<String, dynamic>>> tiendasFuture;
  String busqueda = '';

  @override
  void initState() {
    super.initState();
    tiendasFuture = obtenerTiendas();
  }

  @override
  void dispose() {
    buscadorController.dispose();
    super.dispose();
  }

  // Consultar las tiendas activas.
  Future<List<Map<String, dynamic>>> obtenerTiendas() async {
    final respuesta = await supabase
        .from('tiendas')
        .select()
        .eq('estado', true)
        .order('nombre', ascending: true);

    return List<Map<String, dynamic>>.from(respuesta);
  }

  // Actualizar la lista.
  Future<void> actualizarTiendas() async {
    setState(() {
      tiendasFuture = obtenerTiendas();
    });
    await tiendasFuture;
  }

  // Buscar por nombre, descripción o dirección.
  List<Map<String, dynamic>> filtrarTiendas(
    List<Map<String, dynamic>> tiendas,
  ) {
    if (busqueda.trim().isEmpty) return tiendas;

    final texto = busqueda.trim().toLowerCase();

    return tiendas.where((tienda) {
      final nombre =
          tienda['nombre']?.toString().toLowerCase() ?? '';
      final descripcion =
          tienda['descripcion']?.toString().toLowerCase() ?? '';
      final direccion =
          tienda['direccion']?.toString().toLowerCase() ?? '';

      return nombre.contains(texto) ||
          descripcion.contains(texto) ||
          direccion.contains(texto);
    }).toList();
  }

  // Abrir la pantalla de detalle.
  void abrirDetalleTienda(Map<String, dynamic> tienda) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StoreDetailScreen(tienda: tienda),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoTiendas,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FCF9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(
              Icons.storefront_rounded,
              color: verdePrincipalTiendas,
            ),
            SizedBox(width: 9),
            Text(
              'Tiendas',
              style: TextStyle(
                color: textoTiendas,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                tiendasFuture = obtenerTiendas();
              });
            },
            icon: const Icon(
              Icons.refresh_rounded,
              color: verdePrincipalTiendas,
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: tiendasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: verdePrincipalTiendas,
              ),
            );
          }

          if (snapshot.hasError) {
            return _mensajeEstado(
              Icons.error_outline_rounded,
              'No se pudieron cargar las tiendas',
              'Verifica tu conexión e intenta nuevamente.',
              boton: true,
            );
          }

          final tiendas = snapshot.data ?? [];
          final filtradas = filtrarTiendas(tiendas);

          return RefreshIndicator(
            color: verdePrincipalTiendas,
            onRefresh: actualizarTiendas,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 25),
              children: [
                _banner(),

                // Buscador.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 5),
                  child: TextField(
                    controller: buscadorController,
                    onChanged: (valor) {
                      setState(() => busqueda = valor);
                    },
                    decoration: InputDecoration(
                      hintText: 'Buscar una tienda...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: verdePrincipalTiendas,
                      ),
                      suffixIcon: busqueda.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                buscadorController.clear();
                                setState(() => busqueda = '');
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: const BorderSide(
                          color: Color(0xFFE3EEE7),
                        ),
                      ),
                    ),
                  ),
                ),

                // Encabezado de resultados.
                Padding(
                  padding: const EdgeInsets.fromLTRB(19, 22, 19, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Negocios locales',
                          style: TextStyle(
                            color: verdeOscuroTiendas,
                            fontWeight: FontWeight.bold,
                            fontSize: 19,
                          ),
                        ),
                      ),
                      Text(
                        '${filtradas.length} tiendas',
                        style: const TextStyle(
                          color: verdePrincipalTiendas,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                if (tiendas.isEmpty)
                  _mensajeEstado(
                    Icons.storefront_outlined,
                    'Todavía no hay tiendas',
                    'Pronto encontrarás negocios de tu comunidad.',
                  )
                else if (filtradas.isEmpty)
                  _mensajeEstado(
                    Icons.search_off_rounded,
                    'No encontramos resultados',
                    'Intenta buscar con otro nombre.',
                  )
                else
                  ...filtradas.map(_tarjetaTienda),

                if (filtradas.isNotEmpty) _mensajeFinal(),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFCDEEDB),
        selectedIndex: 1,
        onDestinationSelected: (index) {
          const rutas = [
            '/home',
            '/stores',
            '/orders',
            '/profile',
          ];

          if (index != 1) {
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

  Widget _banner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            verdeOscuroTiendas,
            verdePrincipalTiendas,
            Color(0xFF39A879),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Compra local 🌱',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'Conoce los negocios de tu comunidad y descubre '
                  'todo lo que tienen para ti.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10),
          Icon(
            Icons.storefront_rounded,
            color: Colors.white,
            size: 65,
          ),
        ],
      ),
    );
  }

  Widget _tarjetaTienda(Map<String, dynamic> tienda) {
    final nombre = tienda['nombre']?.toString() ?? 'Tienda';
    final descripcion =
        tienda['descripcion']?.toString() ?? 'Conoce este negocio local';
    final direccion =
        tienda['direccion']?.toString() ?? 'Dirección no registrada';
    final imagen = tienda['imagen_url']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFE5EFE8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(21),
        child: InkWell(
          borderRadius: BorderRadius.circular(21),
          onTap: () => abrirDetalleTienda(tienda),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 78,
                    height: 78,
                    color: verdeTiendas,
                    child: imagen.isNotEmpty
                        ? Image.network(
                            imagen,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.storefront_rounded,
                              color: verdePrincipalTiendas,
                              size: 38,
                            ),
                          )
                        : const Icon(
                            Icons.storefront_rounded,
                            color: verdePrincipalTiendas,
                            size: 38,
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textoTiendas,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        descripcion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: grisTiendas,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: verdePrincipalTiendas,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              direccion,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: grisTiendas,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: verdePrincipalTiendas,
                  size: 17,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mensajeEstado(
    IconData icono,
    String titulo,
    String descripcion, {
    bool boton = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 48, color: verdePrincipalTiendas),
          const SizedBox(height: 14),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textoTiendas,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            descripcion,
            textAlign: TextAlign.center,
            style: const TextStyle(color: grisTiendas),
          ),
          if (boton) ...[
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  tiendasFuture = obtenerTiendas();
                });
              },
              child: const Text('Intentar nuevamente'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _mensajeFinal() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F5E9),
        borderRadius: BorderRadius.circular(21),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.favorite_rounded,
            color: verdePrincipalTiendas,
            size: 30,
          ),
          SizedBox(height: 8),
          Text(
            'Apoya a los negocios de tu comunidad',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: verdeOscuroTiendas,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Cada compra ayuda a fortalecer el comercio local.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textoTiendas,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
