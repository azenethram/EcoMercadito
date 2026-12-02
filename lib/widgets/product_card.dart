
import 'package:flutter/material.dart';

import '../models/shop_data.dart';
import '../screens/product_detail_screen.dart';

// Widget reutilizable que representa una tarjeta de producto.
class ProductCard extends StatelessWidget {
  // Producto que se mostrará en la tarjeta.
  final Product product;

  // Constructor del widget.
  const ProductCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(5),
      child: Card(
        color: Colors.white,
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),

        // Detectar cuando el usuario selecciona el producto.
        child: InkWell(
          onTap: () {
            // Navegar a la pantalla de detalles.
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailScreen(
                  product: product,
                ),
              ),
            );
          },

          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Contenedor destinado a mostrar la fotografía.
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5EC),
                      borderRadius: BorderRadius.circular(14),
                    ),

                    // Comprobar si el producto tiene una URL de imagen.
                    child: product.imageUrl != null &&
                            product.imageUrl!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(
                              product.imageUrl!,
                              width: double.infinity,
                              fit: BoxFit.cover,

                              // Mostrar un indicador mientras carga la imagen.
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) {
                                  return child;
                                }

                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF16865B),
                                  ),
                                );
                              },

                              // Mostrar el emoji si la imagen no carga.
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Text(
                                    product.emoji,
                                    style: const TextStyle(fontSize: 55),
                                  ),
                                );
                              },
                            ),
                          )

                        // Mostrar el emoji cuando no hay imagen registrada.
                        : Center(
                            child: Text(
                              product.emoji,
                              style: const TextStyle(fontSize: 55),
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 10),

                // Nombre del producto.
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 4),

                // Nombre de la tienda.
                Text(
                  product.shop,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 8),

                // Mostrar precio y botón de navegación.
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.price,
                        style: const TextStyle(
                          color: Color(0xFF16865B),
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    // Botón visual para abrir los detalles.
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF16865B),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(7),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
