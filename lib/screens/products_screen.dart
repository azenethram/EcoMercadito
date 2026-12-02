
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/shop_data.dart';
import '../widgets/product_card.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String busqueda = '';

  final supabase = Supabase.instance.client;

  late Future<List<Product>> productosFuture;

  int? categoriaId;
  String tituloCategoria = 'Nuestros productos';
  bool argumentosLeidos = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Recibir el ID enviado desde HomeScreen.
    if (!argumentosLeidos) {
      final argumentos = ModalRoute.of(context)?.settings.arguments;

      if (argumentos is int) {
        categoriaId = argumentos;
        tituloCategoria = _nombreCategoria(argumentos);
      }

      productosFuture = obtenerProductos();
      argumentosLeidos = true;
    }
  }

  // Obtener el nombre de la categoría.
  String _nombreCategoria(int id) {
    switch (id) {
      case 1:
        return 'Frutas y verduras';
      case 2:
        return 'Panadería';
      case 3:
        return 'Lácteos';
      case 4:
        return 'Carnes';
      case 5:
        return 'Abarrotes';
      case 6:
        return 'Bebidas';
      case 7:
        return 'Dulces';
      case 8:
        return 'Artesanías';
      case 9:
        return 'Limpieza';
      case 10:
        return 'Otros';
      default:
        return 'Nuestros productos';
    }
  }

  // Consultar productos activos en Supabase.
  Future<List<Product>> obtenerProductos() async {
    final respuesta = categoriaId == null
        ? await supabase
            .from('productos')
            .select(
              'id, categoria_id, nombre, descripcion, precio, existencia, imagen_url, estado, tiendas(nombre)',
            )
            .eq('estado', true)
            .order('nombre', ascending: true)
        : await supabase
            .from('productos')
            .select(
              'id, categoria_id, nombre, descripcion, precio, existencia, imagen_url, estado, tiendas(nombre)',
            )
            .eq('estado', true)
            .eq('categoria_id', categoriaId!)
            .order('nombre', ascending: true);

    // Convertir los registros a objetos Product.
    return respuesta.map<Product>((fila) {
      final tienda = fila['tiendas'];

      String nombreTienda = 'Tienda local';

      if (tienda is Map) {
        nombreTienda =
            tienda['nombre']?.toString() ?? 'Tienda local';
      } else if (tienda is List && tienda.isNotEmpty) {
        nombreTienda =
            tienda.first['nombre']?.toString() ?? 'Tienda local';
      }

      final precio = num.tryParse(fila['precio'].toString()) ?? 0;

      final identificador = fila['id'] is num
          ? (fila['id'] as num).toInt()
          : int.tryParse(fila['id'].toString());

      final imagen = fila['imagen_url']?.toString();

      return Product(
        id: identificador,
        name: fila['nombre']?.toString() ?? 'Producto sin nombre',
        shop: nombreTienda,
        price: '\$${precio.toStringAsFixed(2)}',
        emoji: '🛍️',
        description:
            fila['descripcion']?.toString() ?? 'Producto local',
        imageUrl: imagen,
      );
    }).toList();
  }

  // Actualizar la lista de productos.
  void recargarProductos() {
    setState(() {
      productosFuture = obtenerProductos();
    });
  }

  // Quitar el filtro y mostrar todos los productos.
  void mostrarTodosLosProductos() {
    setState(() {
      categoriaId = null;
      tituloCategoria = 'Nuestros productos';
      busqueda = '';
      productosFuture = obtenerProductos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF10543D),
        elevation: 0,
        title: Text(
          tituloCategoria,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: recargarProductos,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar productos',
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BUSCADOR.
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (valor) {
                setState(() {
                  busqueda = valor;
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF16865B),
                ),
                suffixIcon: busqueda.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            busqueda = '';
                          });
                        },
                      )
                    : const Icon(Icons.tune),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // LISTA DE PRODUCTOS.
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: productosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF16865B),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 55,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No se pudieron cargar los productos.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: recargarProductos,
                            child: const Text('Intentar nuevamente'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final productos = snapshot.data ?? [];

                // Aplicar el buscador a los productos obtenidos.
                final productosFiltrados = productos.where((producto) {
                  final texto = busqueda.toLowerCase();

                  return producto.name.toLowerCase().contains(texto) ||
                      producto.shop.toLowerCase().contains(texto);
                }).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${productosFiltrados.length} productos disponibles',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10543D),
                              ),
                            ),
                          ),
                          if (categoriaId != null)
                            TextButton(
                              onPressed: mostrarTodosLosProductos,
                              child: const Text('Ver todos'),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Expanded(
                      child: productosFiltrados.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.search_off,
                                    size: 65,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'No encontramos productos',
                                    style: TextStyle(fontSize: 17),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    categoriaId == null
                                        ? 'Intenta con otra búsqueda.'
                                        : 'No hay productos registrados en $tituloCategoria.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: productosFiltrados.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.72,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              itemBuilder: (context, index) {
                                return ProductCard(
                                  product: productosFiltrados[index],
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
